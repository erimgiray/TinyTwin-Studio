# TinyTwin Studio

**TinyTwin Studio** is the internal Windows app for testing Tiny Twin figure parts and running orders from customer photo to finished print.

## Download

**[Download the newest TinyTwin Studio](https://github.com/erimgiray/TinyTwin-Studio/releases/latest/download/TinyTwinStudio.exe)**: a single file with no installer. Run it from somewhere you can write to, like Desktop or Documents.

This link always gives you the newest version. Only the current release is kept, and once installed, the app updates itself (Settings → Updates). Your data lives in `%LOCALAPPDATA%\TinyTwin Studio` and is kept across updates.

## What's here

- `latest.json` holds the version, release notes, download link and SHA-256 checksum. The app reads it to check for updates, and checks the checksum before installing.
- `source/` is the app's source code (Go + JavaScript). The app itself isn't stored in the repository; it's attached to the release.

## Building and publishing

From `source/` (needs Go, Node, Python 3 and the GitHub CLI signed in):

```bash
npm install
./publish.sh 1.6.0 "What changed"
```

This:
1. builds the exe;
2. pushes the source to `main`;
3. creates release `v1.6.0` with the exe and its checksum attached;
4. points `latest.json` at the new release;
5. deletes the older releases.
