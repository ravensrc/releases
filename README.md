# RavenSRC releases

Latest stable versions of RavenSRC products, served as a single JSON file:

```
https://releases.ravensrc.net/latest.json
```

```json
{
  "panel": null,
  "wings": null,
  "ravenbin": null
}
```

Values are the latest stable release of `RavenSRC/Panel`, `RavenSRC/Wings` and `RavenSRC/Ravenbin` without the `v` prefix, or `null` when no stable release exists. Drafts and prereleases are ignored. GitHub Pages serves the file with `Access-Control-Allow-Origin: *`, so it can be fetched from any origin.

## How it works

- `update.yml` runs `scripts/update.sh` on `repository_dispatch`, manual dispatch and hourly. It commits `latest.json` only when the content changes and then deploys it by calling `pages.yml` directly, because a commit pushed with `GITHUB_TOKEN` does not trigger other workflows.
- `pages.yml` publishes `latest.json` to GitHub Pages. It also runs when `latest.json` is changed by a normal push.
- If any release lookup fails, the run fails and the manifest is left untouched.
- Extra keys already present in `latest.json` are preserved.

## Setup

1. Create `RavenSRC/releases` with this content on `main`.
2. Enable Pages with GitHub Actions as the source:

   ```
   gh api -X POST repos/RavenSRC/releases/pages -f build_type=workflow
   ```

3. Run **Update manifest** once from the Actions tab to fill in the versions.
4. Create a fine-grained token with **Contents: Read and write** on `RavenSRC/releases` only. Store it as `CDN_DISPATCH_TOKEN` and store `RavenSRC/releases` as `CDN_REPOSITORY` in Panel, Wings and Ravenbin (secrets or variables).
5. Copy `product-repos/notify-releases.yml` to `.github/workflows/` in Panel, Wings and Ravenbin. If a repository publishes releases from a workflow with `GITHUB_TOKEN`, no `release` event fires, so add the step from that file to the end of the release workflow instead.

Any `repository_dispatch` event type triggers a sync. The notify workflow sends `release-published`.

## Custom domain

1. Add a DNS record: `releases` CNAME `ravensrc.github.io`.
2. Set the domain and enforce HTTPS:

   ```
   gh api -X PUT repos/RavenSRC/releases/pages -f cname=releases.ravensrc.net
   gh api -X PUT repos/RavenSRC/releases/pages -F https_enforced=true
   ```

With the Actions source, a `CNAME` file in the repository is not used. Verifying `ravensrc.net` in the organization's Pages settings is recommended.

## Notes

- The source repositories must be public. Private ones need a token that can read them in place of `github.token` in `update.yml`.
- GitHub disables scheduled workflows after 60 days without repository activity. Re-enable it from the Actions tab if that happens.
- Pages caches responses for about 10 minutes.

## License

MIT
