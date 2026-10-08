## [Unreleased]

- [BUGFIX] Print the full repository URL when a table is wider than the
  terminal. The table turned on its side and cut the URL short before.
- [BUGFIX] Fix `scan` failing with a 414 error on organizations with many repos
- [BUGFIX] Read a version file in full when GitHub truncates it.
- [BUGFIX] Ignore `.tool-versions` entries whose version is not a number, such
  as `nodejs lts`. They stopped the scan before.
- [BUGFIX] Fix `--public-only` and `--private-only` finding nothing.
- [BUGFIX] Keep the repositories that `scan` reads when one batch fails. One
  transient error threw away the whole scan before.
- [BUGFIX] Retry the batch request that `scan` sends, and wait between the
  tries. GitHub answers a 502 now and then, which ended the scan before.
- [BUGFIX] Fail when the GitHub code search stops early. The search allows
  30 requests each minute. A scan that reached that limit reported the
  repositories it had read as a complete result.
- Report that `scan` may miss repositories when the code search answers its
  limit of 1000 results.
- [BUGFIX] Report the status that GitHub answers, such as `401 - Bad
  credentials`. Some machines reported `wrong number of arguments` instead.

## [1.0.0.alpha.1] - 2026-09-19

- Add support for scanning EOL Python versions
- Support aliases for products (e.g., `node` for `nodejs`)
- Add `end_of_life schedule` command

It lists the EOL schedule for a particular product, showing all releases with
their status and EOL dates.

```sh
$ end_of_life schedule ruby
┌─────────────────┬───────────┬────────────────────────────┐
│ Product Release │ Status    │ EOL Date                   │
├─────────────────┼───────────┼────────────────────────────┤
│ ruby@3.4.5      │ Supported │ 2028-03-31 (in 2 years)    │
│ ruby@3.3.9      │ Supported │ 2027-03-31 (in 1 year)     │
│ ruby@3.2.9      │ Supported │ 2026-03-31 (in 1 month)    │
│ ruby@3.1.7      │ EOL       │ 2025-03-31 (10 months ago) │
│ ...             │ ...       │ ...                        │
└─────────────────┴───────────┴────────────────────────────┘
```

## [1.0.0.alpha] - 2025-10-24

- Revamp CLI
  - Now the main command is `end_of_life scan <product>` instead of `end_of_life scan --product=<product>`
- 🎉 Add support for scanning EOL Node.js versions!
- Add support for detecting versions from `mise.toml`.
- Add `check` command to check if specific product releases are EOL:

```sh
$ end_of_life check ruby@3 nodejs@18
┌─────────────────┬───────────┬───────────────────────────┐
│ Product Release │ Status    │ EOL Date                  │
├─────────────────┼───────────┼───────────────────────────┤
│ ruby@3.4.7      │ Supported │ 2028-03-31 (in 2 years)   │
│ nodejs@18.20.8  │ EOL       │ 2025-04-30 (5 months ago) │
└─────────────────┴───────────┴───────────────────────────┘
```

## [0.5.1] - 2025-09-10

- [BUGFIX] Handle when Gemfile pulls version from a file and the file is missing
- [BUGFIX] Handle running end_of_life outside of a bundler project

## [0.5.0] - 2025-09-07

- 🎉 Add support for scanning EOL Rails versions!
  - Use the `--product=rails` option to scan for Rails instead of Ruby.
  - End of Life looks for an exact Rails version on the `Gemfile` file or `Gemfile.lock`.

## [0.4.1] - 2025-05-23

- [BUGFIX] Handle empty/invalid version files
  - if a file like `.ruby-version` was empty, we would parse it it's version as
    `0` which would take precedence over any other file when comparing versions.
  - We now ignore those files and any file which version parses to `0`.

## [0.4.0] - 2025-05-23

- Skip archived repos (by default)

It's possible to include them with the `--include-archived` flag.

- Sort repositories by most recently updated

These are likely the ones one cares more about.

- Require Ruby >= 3.2.0

## [0.3.0]

### Added

- Allow excluding repositories from search. Due to a [limitation] on GitHub's API,
  it's only possible to exclude up to five words.

```sh
$ end_of_life --exclude=repo1,repo2
```

[limitation]: https://docs.github.com/en/search-github/getting-started-with-searching-on-github/troubleshooting-search-queries#limitations-on-query-length

- Allow specifying the repo visibility on search:

```sh
$ end_of_life --public-only
# or
$ end_of_life --private-only
```

- Allow searching repositories inside organizations

```sh
$ end_of_life --org org1

# It's also possible to search on multiple organizations
$ end_of_life --org org1,org2
```

- Fetch EOL Ruby versions from endoflife.date API. This ensures we always use up-to-date data but keep the embedded JSON as a fallback.

- Allow users to specify the maximum number of days away a version can be from EOL. It defaults to 0.

```sh
$ end_of_life --max-eol-days-away 90
```

- Add search methods to RubyVersion

It's possible to query all EOL versions, or the latest one at any given time.

```ruby
EndOfLife::RubyVersion.eol_versions_at(Date.today)
# =>
# [#<EndOfLife::RubyVersion:0x00007f9b1300d858
#   @eol_date=#<Date: 2021-03-31 ((2459305j,0s,0n),+0s,2299161j)>,
#   @version=Gem::Version.new("2.5.9")>,
#  #<EndOfLife::RubyVersion:0x00007f9b1300cea8
#   @eol_date=#<Date: 2020-03-31 ((2458940j,0s,0n),+0s,2299161j)>,
#   @version=Gem::Version.new("2.4.10")>,
#  #<EndOfLife::RubyVersion:0x00007f9b1300cb10
#   @eol_date=#<Date: 2019-03-31 ((2458574j,0s,0n),+0s,2299161j)>,
#   @version=Gem::Version.new("2.3.8")>,
#  #<EndOfLife::RubyVersion:0x00007f9b1300c5e8
#   @eol_date=#<Date: 2018-03-31 ((2458209j,0s,0n),+0s,2299161j)>,
#   @version=Gem::Version.new("2.2.10")>,
#  #<EndOfLife::RubyVersion:0x00007f9b1300c020
#   @eol_date=#<Date: 2017-03-31 ((2457844j,0s,0n),+0s,2299161j)>,
#   @version=Gem::Version.new("2.1.10")>,
#  #<EndOfLife::RubyVersion:0x00007f9b112efbb8
#   @eol_date=#<Date: 2016-02-24 ((2457443j,0s,0n),+0s,2299161j)>,
#   @version=Gem::Version.new("2.0.0.pre.p648")>,
#  #<EndOfLife::RubyVersion:0x00007f9b112ef028
#   @eol_date=#<Date: 2015-02-23 ((2457077j,0s,0n),+0s,2299161j)>,
#   @version=Gem::Version.new("1.9.3.pre.p551")>]

EndOfLife::RubyVersion.latest_eol # returns today's latest EOL version
# =>
# #<EndOfLife::RubyVersion:0x00007f9b1300d858
#  @eol_date=#<Date: 2021-03-31 ((2459305j,0s,0n),+0s,2299161j)>,
#  @version=Gem::Version.new("2.5.9")>

# returns the latest EOL version at a given date
EndOfLife::RubyVersion.latest_eol(at: Date.parse("2024-03-31"))
# =>
# #<EndOfLife::RubyVersion:0x00007f9b1300e7d0
#  @eol_date=#<Date: 2024-03-31 ((2460401j,0s,0n),+0s,2299161j)>,
#  @version=Gem::Version.new("3.0.3")>

EndOfLife::RubyVersion.new("3.0.0").eol?
# => false

EndOfLife::RubyVersion.new("3.0.0").eol?(at: Date.parse("2024-03-31"))
# => true
```

- Using the methods above, we can check whether a Repository is using EOL Ruby versions.

```ruby
# repo with Ruby 3.0 (which is not EOL today)
repo.eol_ruby?
# => false

repo.eol_ruby?(at: Date.parse("2024.04.04"))
# => true
```

### Changed

- `EndOfLife::RubyVersion::EOL` constant was removed in favor of `EndOfLife::RubyVersion.latest_eol` method.

---

## [0.2.0]

### Added

- Allow searching a specific repository.

```sh
$ end_of_life --repo=MatheusRich/ez_attributes
```

- Allow specifying the user used on the repository search.

```sh
$ end_of_life --user=matz # searches on matz's repositories
```

### Fixed

- Load end_of_life JSON database from dynamic path [#10](https://github.com/MatheusRich/end_of_life/pull/10).

  When installed on a fresh Ruby installation without the source code cloned,
  the JSON file couldn't be found because it was looking at the cwd of the
  running process instead of the Gem's lib directory path.

### Changed

- Remove the 100 repo limit on GitHub API [#13](https://github.com/MatheusRich/end_of_life/pull/13)

- Exit with -1 if EOL repos are present.

- Upgrade `octokit` to v4.22, which fixes [a Faraday warning], so we can remove the dependency on the `warning` gem.

[a faraday warning]: https://github.com/octokit/octokit.rb/pull/1359

## [0.1.0]

- Initial release

[unreleased]: https://github.com/MatheusRich/end_of_life/compare/v1.0.0.alpha.1...HEAD
[1.0.0.alpha.1]: https://github.com/MatheusRich/end_of_life/releases/tag/v1.0.0.alpha.1
[1.0.0.alpha]: https://github.com/MatheusRich/end_of_life/releases/tag/v1.0.0.alpha
[0.5.0]: https://github.com/MatheusRich/end_of_life/releases/tag/v0.5.0
[0.4.1]: https://github.com/MatheusRich/end_of_life/releases/tag/v0.4.1
[0.4.0]: https://github.com/MatheusRich/end_of_life/releases/tag/v0.4.0
[0.3.0]: https://github.com/MatheusRich/end_of_life/releases/tag/v0.3.0
[0.2.0]: https://github.com/MatheusRich/end_of_life/releases/tag/v0.2.0
[0.1.0]: https://github.com/MatheusRich/end_of_life/releases/tag/v0.1.0
