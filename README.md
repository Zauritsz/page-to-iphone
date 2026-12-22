# page-to-iphone

Turns one web page into an iPhone app. No Mac needed: GitHub builds it with [xtool](https://github.com/xtool-org/xtool).

**Status: new. The setup script is tested. The app itself has not been built yet, so expect to fix something the first time.**

1. Fill in your page: `node setup.mjs "App name" com.you.appname page.html icon.png`
2. Copy `build-check/app.yml` to `.github/workflows/app.yml` and push. The **iPhone app** check builds it, starts it on a simulated iPhone and keeps the `.ipa` and a screenshot.
3. To put it on your own iPhone, sign and install it with xtool and your own Apple login: `xtool dev`

The app works without internet. Links open in Safari and everything else outside the app is refused. What the page keeps in `localStorage` is saved by the app too, because iOS sometimes clears it.

The `.ipa` from GitHub is not signed, so an iPhone won't install it as it is. Apple can refuse apps that are only a wrapped website, so the page has to be useful by itself.

Test the setup script: `node test.mjs`

GitHub asks for the `workflow` permission when you push a file in `.github/workflows`. In a private repository, Mac builds use up GitHub's free minutes much faster than normal ones.

## License

[MIT](LICENSE): free to use, change and share.
