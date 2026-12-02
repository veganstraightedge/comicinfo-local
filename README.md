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
- Metron's issues give their Comic Vine and GCD IDs. When those issues are saved too, they're linked: one match, with Metron's ID, such as `metron-31660`, and details naming every provider, such as "Metron, Grand Comics Database · Cover date 2012-03-01". An issue nothing links to is its own match, with its provider's ID, such as `comic_vine-140529`.
- `issue` reads each linked issue as its provider's own gem reads it, and merges them: Metron's details, with blanks filled from Comic Vine's, then the GCD's. Any linked issue's ID gives the same merged issue. A Comic Vine issue is read with its saved volume.
- `issue_at` reads the saved issue whose page on any linked provider's site is a URL, merged, or is `nil`.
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

`local.write_records` writes each issue's merged record beside them, as YAML, JSON and Markdown with YAML front matter:

```
series/saga-2012/001.yml
series/saga-2012/001.json
series/saga-2012/001.md
```

The folder is the series made safe for a file name, with the year it began when a provider says. A record has the preferred provider's ID, every linked ID, each provider's page, and each field's merged value with what each provider said:

```yaml
fields:
  colorist:
    value: Fiona Staples
    sources:
      grand_comics_database: Fiona Staples
```

`series/` is made again from `raw/` each time, so what's in it is removed first. Don't edit it by hand.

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
