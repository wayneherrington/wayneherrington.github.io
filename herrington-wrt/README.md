# Herrington WRT — Firmware Build Studio

Independent build automation by Wayne Herrington for the OpenWrt ecosystem. Development preview, not a router-ready firmware release. OpenWrt and the optional helloworld feed are third-party projects, not owned by Herrington WRT.

## What changed
The four original files are integrated into an explicit build pipeline with an idempotent optional feed, device configuration checks, test fixtures, recorded source revisions and image checksums. No automatic flashing or credential collection.

## GitHub Actions
Open the repository Actions tab, select **Herrington WRT**, and choose Run workflow. Pushes validate scripts only. Manually dispatched runs compile the supplied x86-64 generic example. This example is for x86-64 testing; it is not a universal router image. For a particular router, first generate and review its own configuration and change the workflow configuration path.

## Local build (Ubuntu 24.04)
Install the build prerequisites from https://openwrt.org/docs/guide-developer/build-system/install-buildsystem. Run as a regular user from this folder:

```bash
bash test.sh
bash build.sh configs/x86-64.config
```

To generate a device configuration, use the corresponding OpenWrt source and `make menuconfig`, then supply the resulting .config path to build.sh. Set JOBS to limit parallel compilation. OPENWRT_REF can select a reviewed branch or tag; the default follows openwrt-24.10 and is not a pinned reproducible release. ENABLE_HELLOWORLD=1 opts into an unverified third-party feed; it is off by default and does not automatically select its packages. The source and feed revisions are recorded after a successful build.

Artifacts and SHA256SUMS are in output/. Move an existing output directory before rebuilding. Verify exact model/revision and official installation and recovery instructions before flashing any image. Never flash the example onto arbitrary hardware.

## Commercial offering
Custom device configuration, build automation integration and technical support are offered on a quote basis, subject to device validation and agreement on scope. [Commercial inquiry](https://github.com/wayneherrington/wayneherrington.github.io/issues/new?title=Herrington%20WRT%20custom%20build%20inquiry). Do not include secrets in public issues. No paid service or hardware compatibility has been verified yet.

## Licensing
OpenWrt is GPL-2.0 and includes separately licensed components: https://github.com/openwrt/openwrt. Optional feed: https://github.com/fw876/helloworld. Original additions in this project are offered under GPL-2.0-only; existing third-party rights are unaffected. The provenance of the four supplied snippets has not been independently established; review any applicable original notices before commercial redistribution. If distributing binaries, satisfy applicable license obligations, including providing complete corresponding source for GPL-covered components, exact patches, configurations and build scripts. Revision records and links alone are not a source distribution. No binary release is offered here. See https://www.gnu.org/licenses/old-licenses/gpl-2.0.html. This is not an official OpenWrt product.
