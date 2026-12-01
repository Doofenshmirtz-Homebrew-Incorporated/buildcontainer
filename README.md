# buildcontainer

CI image for kaihen, nup-loader, ounce-hbmenu, and brewstore.

It has devkitA64, the Ounce packages (libounce, ouncevk, libkaihen) and
devkitPro's Switch portlibs, including minizip, zlib and liblzma for brewstore.

The workflow publishes:

- `ghcr.io/<lowercase repository owner>/buildcontainer:latest`
- `ghcr.io/<lowercase repository owner>/buildcontainer:<commit-sha>`

After the first publish, make the package public so the other repositories can pull it.

```sh
docker pull ghcr.io/doofenshmirtz-homebrew-incorporated/buildcontainer:latest
docker tag ghcr.io/doofenshmirtz-homebrew-incorporated/buildcontainer:latest ounce-devkit:latest
```
