# Publishing Borealis

1. Review the README and choose a license if you want to permit reuse. No license has been selected. Check the public author name in scripts/Borealis/manifest.ini.
2. Create an empty GitHub repository named Borealis. In GitHub Desktop, add this local repository and publish it, or connect the empty repository from the terminal with the commands below. Choose the visibility you want.
3. Check the Actions run. Download the Borealis-install artifact and extract the enclosed **Borealis-1.1.0.zip**. That inner ZIP is the install package.
4. In Releases, create a release with tag v1.1.0. Attach the install ZIP and note that the previews are offline renders. GitHub's automatic source archives include development files and have a different folder layout.

```sh
git remote add origin https://github.com/YOUR-ACCOUNT/Borealis.git
git push -u origin main
```

For a later release, update the manifest version and README, run both tests with the SDK, then build with python tools/package.py. The package script excludes store.json, logs, preview images, and development tools. Never include game files or the ViceHook runtime.
