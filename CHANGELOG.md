# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-01

### Added
- The gem's scaffolding: `ComicInfo::Local`, scripts, RSpec and RuboCop
- `ComicInfo::Local.new(root:)`: the folder responses are saved in. Without one, it's `COMICINFO_LOCAL_ROOT`, or else `comicinfo-local` in `XDG_DATA_HOME`, or else in `~/.local/share`
- `ComicInfo::Local#recorder(provider)`: saves what a provider answers under the root, for its adapter gem's `recorder:` argument
- `ComicInfo::Local#issue(match)`: a saved issue, as a `ComicInfo::Issue` read as its provider's gem reads it, for a match ID such as `metron-31660`, `comic_vine-140529` or `grand_comics_database-911609`. A Comic Vine issue is read with its saved volume, for its publisher, start year and issue count. An issue Metron links to saved Comic Vine and GCD issues, by its `cv_id` and `gcd_id`, is merged: Metron's, with blanks filled from Comic Vine's, then the GCD's. Any linked issue's ID gives the same merged issue
- `ComicInfo::Local#matches(issue)`: each saved issue with the issue's number in a series whose name contains its series, ignoring case and leading zeros, ranked by `issue.rank`. Linked issues are one match, with the preferred provider's ID, and its details credit every provider. A match is headed with the year its series began, as the providers head theirs, such as "Saga (2012) #1"
- `ComicInfo::Local#issue_at(url)`: the saved issue whose page on any linked provider's site is the URL, merged, or `nil`
- `ComicInfo::Local#write_records`: writes each saved issue's merged record under `series/` as YAML, JSON and Markdown, such as `series/saga-2012/001.yml`, made again from `raw/` each time, and returns their paths
- `ComicInfo::Local#missing_details(issue)`: asks for a Series and a Number when either is blank
- `ComicInfo::Local#name` and `#home_url`: "comicinfo-local" and its GitHub page
- `ComicInfo::Local::Record#path`: where an issue's merged record is written, such as `series/saga-2012/001`: the series made safe for a folder with the year it began, then the number zero-padded
- `ComicInfo::Local::Record#to_h`: an issue's merged record: the preferred provider's ID, every linked ID, each provider's name and page, and each filled field's merged value with what each provider said
- `ComicInfo::Local::Record#to_yaml`, `#to_json` and `#to_markdown`: the record as YAML, as pretty JSON, and as Markdown with the record as YAML front matter, then the issue's heading, title and summary, and a credit linking each provider's page
- `ComicInfo::Local::Store#ids`: the IDs saved for a provider's resource, searches left out
- `ComicInfo::Local::InvalidIssueIDError` and `ComicInfo::Local::NotSavedError`: a match ID that isn't a provider and its ID, or an issue that was never saved
- `ComicInfo::Local::Store#read(key:)`: an API response saved under a root folder, in `raw/<provider>/<resource>/<id>.json`, as a `ComicInfo::Local::Response` with its `url`, `fetched_at` and `body`
- `ComicInfo::Local::Store#write(key:, response:)`: saves a response there, as pretty JSON, replacing what was saved before
- `ComicInfo::Local::Key`: a provider, resource and ID, such as Metron's issue 31660
- `ComicInfo::Local::SearchKey`: a provider, resource and search parameters, saved in `raw/<provider>/<resource>/search/`, named by the sorted, escaped parameters, or by their SHA-256 digest when that's longer than 200 bytes
- `ComicInfo::Local::MetronURL`: where a Metron API response is saved, one issue or a search for issues, read from the end of its URL's path so any base URL works
- `ComicInfo::Local::ComicVineURL`: where a Comic Vine API response is saved, one issue, one volume, or a search or list of volumes or issues. A search's name leaves out its API key, format and field list
- `ComicInfo::Local::GrandComicsDatabaseURL`: where a Grand Comics Database API response is saved, one issue or a search for issues by series name, number and year
- `ComicInfo::Local::Recorder#record(url:, body:)`: saves one provider's API response, with its URL and the time, for an adapter gem to call as it fetches: `metron`, `comic_vine` or `grand_comics_database`
