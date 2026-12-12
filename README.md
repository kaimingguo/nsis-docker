# NSISBI Docker Image

Compile NSIS installer scripts on Linux, macOS or Windows without installing NSIS.

The image is built from [NSISBI][nsisbi], a fork of NSIS that removes the 2 GB size limit on installers. It ships with a set of popular plug-ins, and you can mount more at runtime.

- **Docker Hub:** [`kaimingguo/nsisbi`][hub]
- **Tags:** `latest`, and one per NSISBI version (`3.13.1`, …)
- **Platforms:** `linux/amd64`, `linux/arm64`
- **Installer targets:** `x86-unicode`, `x86-ansi`

## Quick start

Mount the folder that holds your script at `/app` and pass the script name:

```sh
docker run --rm -v "$PWD:/app" kaimingguo/nsisbi installer.nsi
```

```powershell
docker run --rm -v "${PWD}:/app" kaimingguo/nsisbi installer.nsi
```

The installer is written next to the script, unless the script's `OutFile` says otherwise. To try it, run the command from `Examples/` in this repository with `example2.nsi`.

Every argument is passed to `makensis`, which runs with `-V4` by default. For example, to define a symbol and print less:

```sh
docker run --rm -v "$PWD:/app" kaimingguo/nsisbi -V2 -DVERSION=1.2.3 installer.nsi
```

On Linux, add `--user "$(id -u):$(id -g)"` so the installer isn't owned by root.

## Bundled plug-ins

| Plug-in | Version | x86-unicode | x86-ansi |
| --- | --- | :---: | :---: |
| [AccessControl][accesscontrol] | 1.0.8.3 | ✓ | ✓ |
| [NsProcess][nsprocess] | 1.6 | ✓ | ✓ |
| [NSxfer][nsxfer] | 1.2023.8.4 | ✓ | ✓ |
| [NSIS Simple Firewall Plugin][simplefc] | 1.21 | ✓ | ✓ |
| [NSIS Simple Service Plugin][simplesc] | 1.30 | ✓ | ✓ |

## Adding plug-ins at runtime

Mount extra plug-ins and include files when you start the container. They are added alongside the bundled plug-ins instead of replacing them.

| Mount point | Contents | Passed to makensis as |
| --- | --- | --- |
| `/nsis/plugins` | `x86-unicode/`, `x86-ansi/` or `amd64-unicode/` folders of DLLs | `!addplugindir /<arch>` |
| `/nsis/plugins` | DLLs directly in the folder, for the script's own target | `!addplugindir` |
| `/nsis/include` | `.nsh` files | `!addincludedir` |

```sh
docker run --rm \
  -v "$PWD:/app" \
  -v "$PWD/plugins:/nsis/plugins:ro" \
  -v "$PWD/include:/nsis/include:ro" \
  kaimingguo/nsisbi installer.nsi
```

```powershell
docker run --rm `
  -v "${PWD}:/app" `
  -v "${PWD}/plugins:/nsis/plugins:ro" `
  -v "${PWD}/include:/nsis/include:ro" `
  kaimingguo/nsisbi installer.nsi
```

To use other paths, set these environment variables:

| Variable | Default |
| --- | --- |
| `NSIS_PLUGINS_DIR` | `/nsis/plugins` |
| `NSIS_INCLUDE_DIR` | `/nsis/include` |

## Building and testing

```sh
docker build -t nsisbi:test .
tests/run-tests.sh nsisbi:test
```

The tests compile `Examples/example2.nsi` and a script that uses every bundled plug-in, as both Unicode and ANSI. They also check that plug-ins and include files mounted at runtime are found.

To build another NSISBI release, change `NSIS_VERSION` in the `Dockerfile` or pass it as a build argument. This works for 3.12.1 and later, which publish their source as `nsisbi-<version>-src.tar.bz2`:

```sh
docker build --build-arg NSIS_VERSION=3.13.1 -t nsisbi:3.13.1 .
```

## CI/CD

GitHub Actions builds and tests the image on native amd64 and arm64 runners for every pull request and push. A push to `main` then publishes a multi-arch image to Docker Hub, tagged `latest` and the NSISBI version from the `Dockerfile`.

Publishing needs two repository secrets: `DOCKERHUB_USERNAME`, and `DOCKERHUB_TOKEN` (a Docker Hub personal access token with read and write access).

## License

The source in this repository is licensed under the [MIT License](./LICENSE). NSIS, NSISBI and the bundled plug-ins keep their own licenses.

[nsisbi]: https://sourceforge.net/projects/nsisbi
[hub]: https://hub.docker.com/r/kaimingguo/nsisbi
[accesscontrol]: https://nsis.sourceforge.io/AccessControl_plug-in
[nsprocess]: https://nsis.sourceforge.io/NsProcess_plugin
[nsxfer]: https://github.com/negrutiu/nsis-nsxfer
[simplefc]: https://nsis.sourceforge.io/NSIS_Simple_Firewall_Plugin
[simplesc]: https://nsis.sourceforge.io/NSIS_Simple_Service_Plugin
