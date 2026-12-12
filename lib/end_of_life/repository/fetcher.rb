require "json"
require "octokit"

module EndOfLife
  class Repository
    class Fetcher
      BATCH_SIZE = 25
      RAW_CONTENT = "application/vnd.github.raw"
      MAX_CONCURRENT_BATCHES = 10

      def initialize(github_client, options)
        @github_client = github_client
        @product = options[:product]
        @skip_archived = options[:skip_archived]
        @visibility = options[:visibility]

        # The batches run on threads, and Spinel runs threads in parallel with
        # no GVL, so a value built on first use would be built by several
        # threads at once.
        @file_aliases = build_file_aliases
        @blob_fields = build_blob_fields
      end

      def call(full_names)
        results = fetch_in_batches(full_names)

        # A report that lists no repository reads the same as a clean scan, so
        # a scan that reads nothing must fail instead.
        raise GitHub::Error, "GitHub answered no batch of repositories" if every_batch_failed?(results)

        results.compact.flatten
      end

      private

      attr_reader :github_client, :product, :skip_archived, :visibility, :file_aliases, :blob_fields

      # Each worker keeps its own results and the caller puts them in order,
      # because a shared Array needs a lock under Spinel, which has no GVL.
      def fetch_in_batches(full_names)
        batches = full_names.each_slice(BATCH_SIZE).to_a
        workers = [batches.size, MAX_CONCURRENT_BATCHES].min
        results = Array.new(batches.size)

        threads = (0...workers).map do |worker|
          Thread.new do
            worker.step(batches.size - 1, workers).map { |index| [index, fetch(batches[index])] }
          end
        end

        threads.each { |thread| thread.value.each { |index, result| results[index] = result } }
        results
      end

      def every_batch_failed?(results) = !results.empty? && results.none?

      def fetch(full_names)
        response = github_client.post("/graphql", {query: query_for(full_names)}.to_json)

        repositories_in(response).filter_map { |repository| build(repository) }
      rescue GitHub::Error, Faraday::Error, Octokit::Error => e
        warn "\nSkipped #{full_names.size} repositories: #{e.message}"
        nil
      end

      # GitHub sends a null entry for a repository it cannot read, such as one
      # deleted after the code search. The rest of the batch is still valid.
      def repositories_in(response)
        body = response.to_h
        data = body[:data]

        raise GitHub::Error, error_in(body) if data.nil?

        data.to_h.values.compact
      end

      def error_in(body)
        first_error = body[:errors]&.first

        first_error&.[](:message) || "GitHub returned no data for this batch of repositories"
      end

      def build(repository)
        return unless wanted?(repository)

        Repository.new(
          full_name: repository[:nameWithOwner],
          url: repository[:url],
          files: files_in(repository)
        )
      end

      # The code search cannot express these options, so the fetch is where the
      # scan drops the repositories that the user does not want.
      def wanted?(repository)
        return false if skip_archived && repository[:isArchived]

        case visibility
        when :public then !repository[:isPrivate]
        when :private then repository[:isPrivate]
        else true
        end
      end

      def files_in(repository)
        file_aliases.filter_map do |name, path|
          content = content_of(repository, name, path) or next

          InMemoryFile.new(path, content)
        end
      end

      def content_of(repository, name, path)
        blob = repository[name] or return

        blob[:isTruncated] ? whole_file(repository[:nameWithOwner], path) : blob[:text].to_s
      end

      # GraphQL cuts a blob over ~512 KB, and a Gemfile.lock holds its RUBY
      # VERSION stanza at the end. The raw media type reads the whole file,
      # which the JSON one leaves empty over 1 MB.
      def whole_file(full_name, path)
        github_client.contents(full_name, path: path, accept: RAW_CONTENT).to_s
      rescue Octokit::Error
        nil
      end

      def build_file_aliases
        product
          .version_detector
          .relevant_files
          .each_with_index
          .to_h { |path, index| [:"file#{index}", path] }
      end

      def query_for(full_names)
        repositories = full_names.each_with_index.map { |full_name, index| repository_query(full_name, index) }

        "query {\n#{repositories.join}}"
      end

      def repository_query(full_name, index)
        owner, name = full_name.split("/", 2)

        <<~GRAPHQL
          repository#{index}: repository(owner: #{owner.to_json}, name: #{name.to_json}) {
            nameWithOwner
            url
            isArchived
            isPrivate
          #{blob_fields}
          }
        GRAPHQL
      end

      def build_blob_fields
        file_aliases.map { |name, path|
          "  #{name}: object(expression: #{"HEAD:#{path}".to_json}) { ... on Blob { isTruncated text } }"
        }.join("\n")
      end
    end
  end
end
