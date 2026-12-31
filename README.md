# robotooling.com

This branch (`gh-pages`) is the live site: a Maven repository (`maven/`) and the Debian repository for
[temperature-machine](https://github.com/tobyweston/temperature-machine) (`debian/`).

## The Debian repository has two addresses. Publish both

| `sources.list` line | Used by | Reads |
|---|---|---|
| `deb http://robotooling.com/debian stable temperature-machine` | Installs since September 2019 | `debian/dists/`, created by `aptly` |
| `deb [trusted=yes] http://robotooling.com/debian ./` | Older installs | `debian/Packages` and `debian/Packages.gz` |

The files for the older address were deleted in September 2019, which stopped those machines seeing updates. They were
put back in December 2026. They're plain copies, so after every release:

    cp debian/dists/stable/temperature-machine/binary-armhf/Packages{,.gz} debian/

`release_debian_package.sh` in temperature-machine doesn't do this yet. It replaces the whole `debian` folder, so
**running it as it is removes the older address again**.

Releases after 2.2.1 need two packages in the repository: `temperature-machine` and the Java it runs on,
`temperature-machine-jre`. Both have to be in the `Packages` files, at both addresses.
