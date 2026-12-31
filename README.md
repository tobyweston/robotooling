# robotooling.com

This branch (`gh-pages`) is the live site: a Maven repository (`maven/`) and the Debian repository for
[temperature-machine](https://github.com/tobyweston/temperature-machine) (`debian/`).

It's published by GitHub Pages as soon as it's pushed, usually within a minute or two.

| File | What it does |
|---|---|
| `index.html` | The home page, edited by hand |
| `temperature-machine.asc` | The public key for the Debian repository. See [Signing](#signing) |
| `update.sh` | Commits changes to `maven/` and `debian/`, refreshes the folder listings, and **pushes to the live site** |
| `update-directory-indeces.sh` | Rewrites the folder listings (every `index.html` under `maven/` and `debian/`) |
| `update-nexus-index.sh` | Not used any more. See [the Maven index](#the-maven-index) |

## Publishing

There's nothing to build or install: the site is static files, and the scripts only need `git` and the usual Unix tools.
Work on the `gh-pages` branch, and `git pull` first.

**Packages:** use the project's own release process to add them, as copying in a `.jar` or `.deb` by hand isn't enough.
Maven also writes checksums and `maven-metadata.xml`, and `aptly` writes the signed package lists. See
[Maven](#releasing-a-maven-project) and [temperature-machine](#releasing-temperature-machine) below. Both finish with:

    ./update.sh

It commits, refreshes the listings and pushes. If a step fails it stops without pushing, and is safe to run again.

**Anything else** (the home page, styles, scripts or this file): `update.sh` ignores these, so commit and push them
yourself.

To look at the site before publishing, run this and open <http://localhost:8000>:

    python3 -m http.server 8000

To check that a push has gone live (it should say `built`, with your commit):

    gh api repos/tobyweston/robotooling/pages/builds/latest --jq '.status, .commit'

### Releasing a Maven project

You'll need Maven and a JDK.

1. In the project's `pom.xml`, check that `distributionManagement` points at the `maven` folder of **this** checkout. If
   the path is wrong, Maven creates the folder and the release appears to work, but nothing arrives here.
   (`simple-excel` still has an old path, `/Users/toby/code/github/robotooling/maven`.) The release is built from the
   tag, so commit the change before `release:prepare`.
2. Release it. For example, see `RELEASE.md` in [simple-excel](https://github.com/tobyweston/simple-excel).
3. Run `git status` here. The new version's folder should be listed, and `maven-metadata.xml` changed.
4. Run `./update.sh`.

### Releasing temperature-machine

`release_debian_package.sh` in temperature-machine builds and signs the package, copies it into its own clone of this
repository and runs `update.sh`. It needs `sbt`, `aptly`, `ronn` and the private [signing key](#signing).

It only adds the `temperature-machine` package. Releases after 2.2.1 need `temperature-machine-jre` too, so update the
script before the next one.

### The Maven index

`maven/.index` is a search index for repository managers and IDEs. Maven, Gradle and sbt don't use it to download
anything. It has stopped being updated because:

- GitHub Pages doesn't serve folders starting with a dot, so it's a 404 on the live site
- the old indexer (`nexus-indexer-3.0.4-cli.jar`) fails on current versions of Java (tried with 21 and 25)

`maven/.index`, the jar and `update-nexus-index.sh` can all be deleted.

## The Debian repository has two addresses. Publish both

| `sources.list` line | Used by | Reads |
|---|---|---|
| `deb http://robotooling.com/debian stable temperature-machine` | Installs since September 2019 | `debian/dists/`, created by `aptly` |
| `deb [trusted=yes] http://robotooling.com/debian ./` | Older installs | `debian/Packages` and `debian/Packages.gz` |

The files for the older address were deleted in September 2019, which stopped those machines seeing updates. They were
put back in December 2026. They're plain copies of the ones in
`debian/dists/stable/temperature-machine/binary-armhf/`, and `update.sh` makes them each time it runs.

Releases after 2.2.1 need two packages in the repository: `temperature-machine` and the Java it runs on,
`temperature-machine-jre`. Both have to be in the `Packages` files, at both addresses.

### Signing

The packages are signed with key `00258F48226612AE`. Releases have to keep using it, as it's the one people have added.
Check that you have the private half with `gpg --list-secret-keys 00258F48226612AE`.

The public half is `temperature-machine.asc`, which people download when they set up the repository (the steps are on the
home page). It's kept outside `debian/` because a release replaces that whole folder. It was exported with:

    gpg --armor --export 39E273602C8E7CE30DDDC32700258F48226612AE > temperature-machine.asc

The older address isn't signed (it has no `Release` file), so it only works with `trusted=yes`.

### Checking a release

On a Pi, for each address:

    sudo apt-get update
    apt-cache policy temperature-machine

The new version should be the "Candidate".
