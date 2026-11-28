# buildcontainer

CI image for kaihen, nup-loader, and ounce-hbmenu.

The workflow publishes:

- `ghcr.io/<lowercase repository owner>/buildcontainer:latest`
- `ghcr.io/<lowercase repository owner>/buildcontainer:<commit-sha>`

After the first publish, make the package public so the other repositories can pull it.

```sh
docker pull ghcr.io/doofenshmirtz-homebrew-incorporated/buildcontainer:latest
docker tag ghcr.io/doofenshmirtz-homebrew-incorporated/buildcontainer:latest ounce-devkit:latest
```
