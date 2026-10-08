module EndOfLife
  class Repository
    class Search
      # The code search endpoint answers 1000 results at most for one query.
      MAX_RESULTS = 1000
      STOPPED_EARLY = "GitHub stopped the search after %{found} files. " \
        "The search allows 30 requests each minute. Please try again in a minute."
      CAPPED = "GitHub answered %{found} matching files, which is the limit for one search. " \
        "Some repositories may be missing. Use --org or --repo to search in parts."

      attr_reader :github, :options

      def initialize(github, options)
        @github = github
        @options = options
      end

      # GitHub doesn't have a way to get repos that contain specific files.
      # The language filter sort of works, but it might miss some repos that
      # use a language, but it's not the main one.
      #
      # We have to use the code search endpoint to find files matching the
      # product we're interested in and then extract the repositories from
      # the results.
      def result
        github.auto_paginate = true
        options[:user] ||= github.user.login

        response = github.search_code(Query.new(options).to_s)
        report_missing_files(response)

        full_names_in(response)
      end

      private

      def report_missing_files(response)
        found = response.items.size

        if found >= MAX_RESULTS
          warn "\n#{format(CAPPED, found:)}"
        elsif more_pages?
          raise GitHub::Error, format(STOPPED_EARLY, found:)
        end
      end

      # Octokit ends its pagination when the search budget runs out, and it
      # raises nothing. A `next` link on the last response means the loop
      # stopped there, and not at the end of the results.
      def more_pages? = !github.last_response.rels[:next].nil?

      def full_names_in(response) = response.items.map { |item| item.repository.full_name }.uniq
    end
  end
end
