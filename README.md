# comicinfo-local

Looks up comic details saved on disk, for the [comicinfo](https://github.com/veganstraightedge/comicinfo) gem.

`ComicInfo::Local` is a metadata source like its siblings [comicinfo-metron](https://github.com/veganstraightedge/comicinfo-metron), [comicinfo-comic_vine](https://github.com/veganstraightedge/comicinfo-comic_vine) and [comicinfo-grand_comics_database](https://github.com/veganstraightedge/comicinfo-grand_comics_database). It keeps what they fetch, and reads it back later with no network.

## Installation

```ruby
gem 'comicinfo-local'
```

## Usage

Hand each adapter a recorder, and everything it fetches is saved:

```ruby
require 'comicinfo/local'

local = ComicInfo::Local.new

metron     = ComicInfo::Metron.new token: token, user_agent: 'MyApp/1.0', recorder: local.recorder('metron')
comic_vine = ComicInfo::ComicVine.new api_key: key, user_agent: 'MyApp/1.0', recorder: local.recorder('comic_vine')
gcd        = ComicInfo::GrandComicsDatabase.new user_agent: 'MyApp/1.0', recorder: local.recorder('grand_comics_database')
```

Later, offline, `local` is a source like the others:

```ruby
issue   = ComicInfo.load 'path/to/ComicInfo.xml'
matches = local.matches issue    # best first
found   = local.issue matches[0] # after a person picks one
updated = issue.with_blanks_filled_from found
```

- `matches` needs a Series and a Number. It finds every saved issue with that number in a series whose name contains the issue's series, ignoring case and leading zeros, from every provider.
- A match's ID is its provider and the provider's own ID, such as `metron-31660`. Its details name the provider, such as "Metron · Cover date 2012-03-01".
- `issue` reads the saved issue as the provider's own gem reads it. A Comic Vine issue is read with its saved volume.
- `issue_at` reads the saved issue whose page on its provider's site is a URL, or is `nil`.
- A match ID that isn't one of comicinfo-local's raises `ComicInfo::Local::InvalidIssueIDError`, and one never saved raises `ComicInfo::Local::NotSavedError`.

## Where it's saved

The root folder is, in order:

1. `ComicInfo::Local.new(root:)`
2. `COMICINFO_LOCAL_ROOT`
3. `comicinfo-local` in `XDG_DATA_HOME`
4. `~/.local/share/comicinfo-local`

Each response is a JSON file with its `url`, `fetched_at` and `body`, the response as the API answered:

```
raw/metron/issue/31660.json
raw/metron/issue/search/cover_year=2012&number=1&series_name=Saga.json
raw/comic_vine/issue/140529.json
raw/comic_vine/volume/23437.json
raw/grand_comics_database/issue/911609.json
```

A search is named by its parameters, or by their SHA-256 digest when that's too long for a file name. API keys are never saved.

## Credit

Whatever shows the saved details must credit and link to the provider they came from, as its gem says. Each match's details name it.

## Development

```sh
script/setup  # bundle install
script/test   # specs and RuboCop
```

Until the adapters' `recorder:` argument is released, the Gemfile takes them from their checkouts next to this one.

## License

[MIT](LICENSE.md)
