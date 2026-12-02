# comicinfo-local

Looks up comic details saved on disk, for the [comicinfo](https://github.com/veganstraightedge/comicinfo) gem.

`ComicInfo::Local` is a metadata source like its siblings [comicinfo-metron](https://github.com/veganstraightedge/comicinfo-metron), [comicinfo-comic_vine](https://github.com/veganstraightedge/comicinfo-comic_vine) and [comicinfo-grand_comics_database](https://github.com/veganstraightedge/comicinfo-grand_comics_database). It reads what they fetched and saved earlier, so it needs no network.

Not working yet.

## Development

```sh
script/setup  # bundle install
script/test   # specs and RuboCop
```

## License

[MIT](LICENSE.md)
