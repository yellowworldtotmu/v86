# v86 emulator

A hosted copy of the [copy.sh/v86](https://github.com/copy/v86) browser demo. It
runs x86 operating systems in the browser with WebAssembly.

Live site: https://v86-emulator-dc7w9o.freebuff.site

## What this repo contains

- `build.sh` - makes the `public/` folder that you deploy.
- `images.txt` - the disk images hosted by this instance.
- `profiles.txt` - the operating systems listed on the page.
- `worker.js` - a small Cloudflare Worker that serves `public/` as static files.
- `manifest.json` - deploy settings for Cloudflare Workers.

The page files, the WebAssembly build and the disk images are not stored in this
repo. `build.sh` downloads them. The output is about 89 MB.

## Why the images are copied

`i.copy.sh` sends `Access-Control-Allow-Origin` only for `https://copy.sh`. Other
sites cannot download the images from it, so this site serves them from its own
domain. `build.sh` downloads them into `public/images/`.

## How the build works

1. It downloads `index.html`, `v86.css`, `manifest.json` and `192.png` from the
   upstream v86 project.
2. It removes the rows of `index.html` for systems that are not in
   `profiles.txt`.
3. It downloads the v86 browser bundle, the wasm build, the BIOS ROMs, the
   xterm.js terminal and the disk images.

The browser bundle is the upstream build with one small change: the page loads
images from its own domain, not from `i.copy.sh`. This repo fetches a copy of
that bundle from the live site. To make it yourself:

```sh
git clone https://github.com/copy/v86.git
cd v86
make build/v86_all.js
```

## Build

You need `bash`, `curl` and `awk`.

```sh
bash build.sh
```

Test it locally:

```sh
python3 -m http.server --directory public 8000
```

Then open http://localhost:8000/?profile=freedos

## Deploy

Static host, for example Render:

- Build command: `bash build.sh`
- Publish directory: `public`

Cloudflare Workers:

- Deploy `worker.js` with `manifest.json`. The manifest serves `public/` as the
  static assets folder.

## Add another system

1. Add the image file name to `images.txt`.
2. Add the profile id to `profiles.txt`.
3. Run `bash build.sh` again.

## License

v86 is distributed under the Simplified BSD License. See `LICENSE`.
