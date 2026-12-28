# Dashwise for Umbrel

Independent packaging of [Dashwise v0.5](https://github.com/andreasmolnardev/dashwise/tree/159309a8d1ba7d51b504cb08f02e74af7627c785), the stable release before the 1.0 release candidates. No affiliation with upstream. One image provides three separate non-root service commands: `web`, `db` and `jobs`. Only the web service belongs behind the authenticated Umbrel proxy. Keep the others private.

## Build and verification

Run `sh build.sh` from a clean checkout with Git and Docker, then `sh test.sh` on a disposable native Linux AMD64 or ARM64 builder. This starts all three services on an isolated network and tests HTTP readiness and database authentication. The workflow joins only the tested digests. Umbrel installation tests are separate.

Mount `/app/pb_data` writable by UID 1000 on `db`. Set a shared unique `PB_ADMIN_PASSWORD` and `PB_ADMIN_EMAIL` at runtime. Use service names `pocketbase`, `jobs`, `dashwise` on the application network. Set `PB_URL` and `DASHWISE_URL` as in `test.sh`. Never expose the database or job runner directly.

## Sources and changes

Dashwise by Andreas Molnar and contributors, GPL-3.0. The image includes the complete upstream source, license and adjusted dependency manifests under `/app`. Packaging changes: Node 22, Next.js 16.5.3 and React 19.2.9 instead of the earlier locked dependencies, a complete global search configuration for new accounts, local greeting and date instead of unconfigured remote widgets, serial database setup, non-root execution and shared runtime image. The build scripts here are also GPL-3.0. Original icons by [selfh.st](https://github.com/selfhst/icons) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), as bundled by Dashwise. Trademarks belong to their owners.

[PocketBase 0.30.4](https://github.com/pocketbase/pocketbase/tree/v0.30.4) and [Shoutrrr 0.28.0](https://github.com/nicholas-fedor/shoutrrr/tree/v0.28.0) use upstream binaries verified against release digests. Their MIT licenses and Shoutrrr notices are included in `/app/bin`.
