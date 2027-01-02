# Changelog

## [0.51.0](https://github.com/this-is-tobi/github-workflows/compare/v0.50.0...v0.51.0) (2027-01-02)


### ⚠ BREAKING CHANGES

* **attest-go:** attest-go.yml has no CHECKSUMS_FILE input any more, and has to run in the same run as release-go.yml. A build of your own uploads its checksums file as an artifact named `checksums-<tag>`: see docs/33-attest-go.md.

### Features

* **attest-go:** a release is attested and published only as it was built ([4272e91](https://github.com/this-is-tobi/github-workflows/commit/4272e917ede58808f6441e63b45f95111d98122a))
* **attest-go:** a release is held to its own build with nothing to configure ([2273799](https://github.com/this-is-tobi/github-workflows/commit/227379911621b8ebcb1a51ed8724c125042c7780))
* **release-app:** the major and minor tags move in one push, as the App when asked ([1fc8ce0](https://github.com/this-is-tobi/github-workflows/commit/1fc8ce0e921ce93e99ff067d1c4d609c094b997d))


### Bug Fixes

* **release-app:** a re-run fails while the release it skipped is still a draft ([4b8f541](https://github.com/this-is-tobi/github-workflows/commit/4b8f541006431a8dd587366a507f5b81b3e7e545))
* **release-app:** the major and minor tags are the App's whenever it is supplied ([b1cd2f4](https://github.com/this-is-tobi/github-workflows/commit/b1cd2f4d63e3914bff9aab7bf6751b7cae4ca4ac))
* **release-go:** goreleaser is one release, moved by a pull request ([cb689c2](https://github.com/this-is-tobi/github-workflows/commit/cb689c20416e49ed6926fc1084ec9219447b7d0a))


### Dependencies

* **deps:** update peter-evans/create-pull-request to v8.1.6 ([12d06ac](https://github.com/this-is-tobi/github-workflows/commit/12d06ac8c6d56dfdd064be87cbd4495e74f33045))
* **deps:** update peter-evans/create-pull-request to v8.1.7 ([fb6b9cb](https://github.com/this-is-tobi/github-workflows/commit/fb6b9cb2bf00a1797c5c7c07e23d0b4ba7601a3d))

## [0.50.0](https://github.com/this-is-tobi/github-workflows/compare/v0.49.0...v0.50.0) (2026-12-29)


### Features

* **report-failure:** an issue is open while a scheduled workflow fails ([93f73eb](https://github.com/this-is-tobi/github-workflows/commit/93f73eb6d926ce4825965723fec872a8d44388d0))


### Dependencies

* **deps:** update peter-evans/create-pull-request to v8.1.5 ([ec5125b](https://github.com/this-is-tobi/github-workflows/commit/ec5125bef0156b829fece719fdebb037c453edd5))
* **deps:** update zizmor to v1.34.0 ([7ae4916](https://github.com/this-is-tobi/github-workflows/commit/7ae491689a15c6f421a237bed2126eda67dca1ee))

## [0.49.0](https://github.com/this-is-tobi/github-workflows/compare/v0.48.11...v0.49.0) (2026-12-28)


### ⚠ BREAKING CHANGES

* **runners:** RUNS_ON defaults to ubuntu-26.04. Pass '["ubuntu-24.04"]' to stay on the older image. test-kube-deployment uses the Helm of the image, which is Helm 4 there and Helm 3 on 24.04. A Go cache is found on the image it was saved on alone, so the first run of each job starts without one.

### Features

* **runners:** the workflows run on Ubuntu 26.04 by default ([1027207](https://github.com/this-is-tobi/github-workflows/commit/102720722a76a76f5db645aa1f13c6b6770ca246))
* **test-go:** the tests can keep a cache of their own ([571bfd4](https://github.com/this-is-tobi/github-workflows/commit/571bfd454af8103b4200e083d12c658fa68c57d5))


### Bug Fixes

* **test-kube-deployment:** an image for several platforms can be loaded with Docker 29 ([c6ce4fe](https://github.com/this-is-tobi/github-workflows/commit/c6ce4fe9d2adf70f9831500a1a941782c0a2c5f2))
* **test-kube-deployment:** the cluster that is deleted is the one it created ([fc0342f](https://github.com/this-is-tobi/github-workflows/commit/fc0342ffe4ba7085c362275189965ed01047c6cb))

## [0.48.11](https://github.com/this-is-tobi/github-workflows/compare/v0.48.10...v0.48.11) (2026-12-26)


### Bug Fixes

* **release-npm:** restore no cache in the job that publishes ([d1a8ac8](https://github.com/this-is-tobi/github-workflows/commit/d1a8ac84bc9fb005eca7ebe175dc2612679c9ec2))


### Performance Improvements

* **test-playwright:** skip the dependency cache for bun ([020521b](https://github.com/this-is-tobi/github-workflows/commit/020521b7c27216e53dafc5334e33d86ac6af0408))

## [0.48.10](https://github.com/this-is-tobi/github-workflows/compare/v0.48.9...v0.48.10) (2026-12-23)


### Bug Fixes

* **release-app:** keep the release notes out of the release-outputs map ([0008153](https://github.com/this-is-tobi/github-workflows/commit/00081531665f9fa06ed7935d1e0a059c4c6ef467))

## [0.48.9](https://github.com/this-is-tobi/github-workflows/compare/v0.48.8...v0.48.9) (2026-12-19)


### Dependencies

* **deps:** update actions/create-github-app-token to v3.5.0 ([cacf26c](https://github.com/this-is-tobi/github-workflows/commit/cacf26c95c44e7b200d561235e8999d7fca613e0))
* **deps:** update golangci/golangci-lint-action to v10 ([45b06af](https://github.com/this-is-tobi/github-workflows/commit/45b06af1d5511d1394a74ea68135ad1b24939f5a))
* **deps:** update googleapis/release-please-action to v5.0.4 ([4dde298](https://github.com/this-is-tobi/github-workflows/commit/4dde29871ee6e8f0429e92d9800f66c46de9904f))
* **deps:** update marocchino/sticky-pull-request-comment to v4.0.2 ([535c71c](https://github.com/this-is-tobi/github-workflows/commit/535c71cd5b345c742176618a0a6d48c5f7e19663))
* **deps:** update oras-project/setup-oras to v2.0.5 ([8c13580](https://github.com/this-is-tobi/github-workflows/commit/8c13580deef5084626276477d3d49be8e3b7c60d))
* **deps:** update sonarsource/sonarqube-scan-action to v9 ([bb0b3a1](https://github.com/this-is-tobi/github-workflows/commit/bb0b3a108616e84cb5c8c4a0d674020ed0ed5570))

## [0.48.8](https://github.com/this-is-tobi/github-workflows/compare/v0.48.7...v0.48.8) (2026-12-15)


### Dependencies

* **deps:** update github/codeql-action to v4.39.7 ([e23aac6](https://github.com/this-is-tobi/github-workflows/commit/e23aac6384a645644e2a8d522216f2a7b4dec5fa))
* **deps:** update googleapis/release-please-action to v5.0.3 ([655283d](https://github.com/this-is-tobi/github-workflows/commit/655283dcbf3debc86317db8852b12818174b9d91))
* **deps:** update peter-evans/create-pull-request to v8.1.4 ([1fc5d74](https://github.com/this-is-tobi/github-workflows/commit/1fc5d74f27a717bef1904cf9a1dcef5b8a85bf8b))

## [0.48.7](https://github.com/this-is-tobi/github-workflows/compare/v0.48.6...v0.48.7) (2026-12-11)


### Dependencies

* **deps:** update golang.org/x/vuln/cmd/govulncheck to v1.11.0 ([7f9f389](https://github.com/this-is-tobi/github-workflows/commit/7f9f389ae2411498e4de43074f9dd413c0ba22da))
* **deps:** update marocchino/sticky-pull-request-comment to v4 ([ec04cec](https://github.com/this-is-tobi/github-workflows/commit/ec04cec6ca5c856cc6b219bdba4651e2c61830a2))

## [0.48.6](https://github.com/this-is-tobi/github-workflows/compare/v0.48.5...v0.48.6) (2026-12-10)


### Dependencies

* **deps:** update github/codeql-action to v4.39.6 ([8953a99](https://github.com/this-is-tobi/github-workflows/commit/8953a99586029a6597cd903436bc906e739f69ce))
* **deps:** update googleapis/release-please-action to v5.0.1 ([27877f2](https://github.com/this-is-tobi/github-workflows/commit/27877f27f062545a9b51e9a91c27945a158031d3))
* **deps:** update googleapis/release-please-action to v5.0.2 ([40a2f17](https://github.com/this-is-tobi/github-workflows/commit/40a2f17a4f28a125e355337a08721e830b06d2d2))

## [0.48.5](https://github.com/this-is-tobi/github-workflows/compare/v0.48.4...v0.48.5) (2026-12-02)


### Dependencies

* **deps:** update actions/setup-node to v7.2.0 ([5d6e0f5](https://github.com/this-is-tobi/github-workflows/commit/5d6e0f535b3deebf3acb9f17c3e7fa8d02adb867))
* **deps:** update aquasecurity/trivy to v0.77.0 ([06e449e](https://github.com/this-is-tobi/github-workflows/commit/06e449ed5abd7fb52b7ca49483e1fa2af937dcb1))

## [0.48.4](https://github.com/this-is-tobi/github-workflows/compare/v0.48.3...v0.48.4) (2026-11-24)


### Dependencies

* **deps:** update anchore/sbom-action to v0.24.4 ([f764098](https://github.com/this-is-tobi/github-workflows/commit/f764098d81e8887b98c940a97e916ed51245878e))
* **deps:** update github/codeql-action to v4.39.4 ([4debe78](https://github.com/this-is-tobi/github-workflows/commit/4debe785fce1b86fff45928320bc3d75e36aee73))
* **deps:** update github/codeql-action to v4.39.5 ([fb88195](https://github.com/this-is-tobi/github-workflows/commit/fb88195f9a78295559eebb3ebc5e9a32f43a89eb))
* **deps:** update sigstore/cosign-installer to v4.1.4 ([0ab99f5](https://github.com/this-is-tobi/github-workflows/commit/0ab99f5cf79bc648ddede4ee44275d4fd81c83e2))
* **deps:** update sonarsource/sonarqube-scan-action to v8.5.1 ([dfb2e40](https://github.com/this-is-tobi/github-workflows/commit/dfb2e406dde5048533d8ecad458857a9d0380e02))
* **deps:** update zizmor to v1.33.0 ([3c84092](https://github.com/this-is-tobi/github-workflows/commit/3c8409263f55a23d53d5a442c7e4c83716606a5f))
* **deps:** update zizmor to v1.33.1 ([9a9f783](https://github.com/this-is-tobi/github-workflows/commit/9a9f783e2fd7aca50a0f1a914821648343c187a6))

## [0.48.3](https://github.com/this-is-tobi/github-workflows/compare/v0.48.2...v0.48.3) (2026-11-19)


### Dependencies

* **deps:** update actions/create-github-app-token to v3.4.0 ([8ed239a](https://github.com/this-is-tobi/github-workflows/commit/8ed239a2ffce719097edde7813f0dd3a64a8a6d8))
* **deps:** update actions/setup-go to v7.1.0 ([735a8cb](https://github.com/this-is-tobi/github-workflows/commit/735a8cb6729925f463e83f705f76ac998a8b9037))
* **deps:** update golang.org/x/vuln/cmd/govulncheck to v1.10.0 ([afbf8fe](https://github.com/this-is-tobi/github-workflows/commit/afbf8fe9a02e22bd113fc0e0e8a933d654d7e3b1))
* **deps:** update oras-project/setup-oras to v2.0.4 ([f8d9143](https://github.com/this-is-tobi/github-workflows/commit/f8d914395c0020e9e9342fbb3b90b8c33e19bbf4))
* **deps:** update ossf/scorecard-action to v2.6.0 ([8cb435f](https://github.com/this-is-tobi/github-workflows/commit/8cb435f2c85da9f3f802b993bb24a0785b9496ac))

## [0.48.2](https://github.com/this-is-tobi/github-workflows/compare/v0.48.1...v0.48.2) (2026-11-13)


### Dependencies

* **deps:** update azure/setup-helm to v5.1.0 ([0f4a74c](https://github.com/this-is-tobi/github-workflows/commit/0f4a74cf5ad2f32deb393fd51a75e1ce7f98a3da))
* **deps:** update peter-evans/create-pull-request to v8.1.3 ([653fd3e](https://github.com/this-is-tobi/github-workflows/commit/653fd3e63e732f8696f3038189dab999becaa879))
* **deps:** update sonarsource/sonarqube-scan-action to v8.5.0 ([6295c1e](https://github.com/this-is-tobi/github-workflows/commit/6295c1ef7eb41341d8be5b174549db9ded96181d))

## [0.48.1](https://github.com/this-is-tobi/github-workflows/compare/v0.48.0...v0.48.1) (2026-11-09)


### Dependencies

* **deps:** update browser-actions/setup-edge to v1.1.3 ([eca502e](https://github.com/this-is-tobi/github-workflows/commit/eca502ead1a95f4bc98cf97b6aaa1b658490cd41))
* **deps:** update peter-evans/create-pull-request to v8.1.2 ([8c554a9](https://github.com/this-is-tobi/github-workflows/commit/8c554a9d08f10510cee1d3f43cbf544ded45e8ae))

## [0.48.0](https://github.com/this-is-tobi/github-workflows/compare/v0.47.1...v0.48.0) (2026-11-06)


### Features

* **scan-trivy:** pin the Trivy version so Renovate can bump it ([511111d](https://github.com/this-is-tobi/github-workflows/commit/511111d181bcca53062aebfeb41b87b0ed0a023c))


### Dependencies

* **deps:** update aquasecurity/trivy to v0.76.2 ([3120f1c](https://github.com/this-is-tobi/github-workflows/commit/3120f1cd4623860a48c72b64e839335d194f57cf))

## [0.47.1](https://github.com/this-is-tobi/github-workflows/compare/v0.47.0...v0.47.1) (2026-11-05)


### Dependencies

* **deps:** update bufbuild/buf-action to v1.7.0 ([6832b26](https://github.com/this-is-tobi/github-workflows/commit/6832b26e0062fef3fb527505ba4f08167a31fa5a))
* **deps:** update docker/login-action to v4.8.0 ([49d3c58](https://github.com/this-is-tobi/github-workflows/commit/49d3c58c6c55e995d43b9320aa1f6b9e2f02ff56))
* **deps:** update github/codeql-action to v4.39.2 ([d1439d9](https://github.com/this-is-tobi/github-workflows/commit/d1439d9d02fa2da8ad99f976c5b645c356638ad4))
* **deps:** update github/codeql-action to v4.39.3 ([1ddadeb](https://github.com/this-is-tobi/github-workflows/commit/1ddadebe81dc9fc0479369f47042d2c90684ad83))
* **deps:** update helm/kind-action to v1.15.2 ([d109250](https://github.com/this-is-tobi/github-workflows/commit/d109250b39d8e14550bfa4e246851720fea3a649))
* **deps:** update sigstore/cosign-installer to v4.1.3 ([b88624e](https://github.com/this-is-tobi/github-workflows/commit/b88624ef94da044cc89c213ae52f89e2541fd68d))
* **deps:** update sonarsource/sonarqube-scan-action to v8.4.1 ([3c3da56](https://github.com/this-is-tobi/github-workflows/commit/3c3da560e6c0b212153f329c87d7ee95ae65ad69))

## [0.47.0](https://github.com/this-is-tobi/github-workflows/compare/v0.46.1...v0.47.0) (2026-11-03)


### Features

* **lint-actions:** add a reusable workflow linting workflows with actionlint ([11e024d](https://github.com/this-is-tobi/github-workflows/commit/11e024df2cdacba618566fe4acb34da402ee5f8f))


### Bug Fixes

* **release-helm:** retry a failed OCI push and list the charts pushed before it ([dcc37a5](https://github.com/this-is-tobi/github-workflows/commit/dcc37a5bd1488d2912ef14fce97aab7503a11508))


### Dependencies

* **deps:** update chart-releaser to v1.10.0 ([960673a](https://github.com/this-is-tobi/github-workflows/commit/960673ab0fecedc7f462bbc8c6898535a3eb29fb))
* **deps:** update chart-releaser to v1.10.1 ([4bad6aa](https://github.com/this-is-tobi/github-workflows/commit/4bad6aa0d389d71914bc13cc89080469e45c064b))
* **deps:** update helm/chart-releaser-action to v1.9.0 ([389b30d](https://github.com/this-is-tobi/github-workflows/commit/389b30dfc125b029591c3698679c9bc451f92274))
* **deps:** update zizmor to v1.32.0 ([63be311](https://github.com/this-is-tobi/github-workflows/commit/63be311c476b54835fe7377ede689edb3c702646))

## [0.46.1](https://github.com/this-is-tobi/github-workflows/compare/v0.46.0...v0.46.1) (2026-10-28)


### Bug Fixes

* **sync-prerelease-branch:** keep a single anchor commit on the prerelease branch ([fe32303](https://github.com/this-is-tobi/github-workflows/commit/fe323037cc9112e49b13c02e85cb109dd1515f37))

## [0.46.0](https://github.com/this-is-tobi/github-workflows/compare/v0.45.0...v0.46.0) (2026-10-28)


### Features

* **attest-go:** publish a draft release once everything is attached ([1ce2e00](https://github.com/this-is-tobi/github-workflows/commit/1ce2e00795c912a27e6c7e1558ba8aa9cc180c8e))


### Dependencies

* **deps:** update chart-releaser to v1.9.0 ([d3a867e](https://github.com/this-is-tobi/github-workflows/commit/d3a867e201ac1d393f8ce18807a536f0969abe6d))
* **deps:** update helm/chart-releaser-action to v1.8.0 ([18b125f](https://github.com/this-is-tobi/github-workflows/commit/18b125ff2b54bf4874cfc55e1cff9079672acb18))
* **deps:** update oras-project/setup-oras to v2.0.3 ([3fd123d](https://github.com/this-is-tobi/github-workflows/commit/3fd123d559b1930f3bbb0054d7a801f9a5abb0bb))
* **deps:** update sonarsource/sonarqube-scan-action to v8.4.0 ([85721be](https://github.com/this-is-tobi/github-workflows/commit/85721be3f4eb8d351b316f85b6b261a50448cdcd))

## [0.45.0](https://github.com/this-is-tobi/github-workflows/compare/v0.44.1...v0.45.0) (2026-10-26)


### Features

* **build-docker:** make the short-sha tag optional ([22e81de](https://github.com/this-is-tobi/github-workflows/commit/22e81de532f1fe9211b35d9acdc605750d9037d8))


### Bug Fixes

* **build-docker:** stamp the image tag as org.opencontainers.image.version ([ef0f773](https://github.com/this-is-tobi/github-workflows/commit/ef0f773b44e87ca7843621f29692133c8925dc67))
* **clean-images:** don't fail when a package's last tagged version can't be deleted ([68a9ce6](https://github.com/this-is-tobi/github-workflows/commit/68a9ce64b4080c5655f5e8881ffa5e0a413f6c4b))
* **sync-prerelease-branch:** let the app token write workflows ([f0db82f](https://github.com/this-is-tobi/github-workflows/commit/f0db82f31db4013f28843a41917d50e8fde6a861))

## [0.44.1](https://github.com/this-is-tobi/github-workflows/compare/v0.44.0...v0.44.1) (2026-10-23)


### Dependencies

* **deps:** update docker/login-action to v4.7.0 ([d2b76c8](https://github.com/this-is-tobi/github-workflows/commit/d2b76c831428592fa29d35b1cbed9f6628ecafd1))

## [0.44.0](https://github.com/this-is-tobi/github-workflows/compare/v0.43.1...v0.44.0) (2026-10-22)


### Features

* **build-docker:** push single-job builds directly instead of merging ([e70551f](https://github.com/this-is-tobi/github-workflows/commit/e70551f3d5cd506bc019cabd2cad05bc25a83674))


### Performance Improvements

* **build-docker:** do not set up a buildx builder in the merge job ([f1884ba](https://github.com/this-is-tobi/github-workflows/commit/f1884ba903631c55d203843e9baca1611256c03d))
* **scan:** do not wait for GitHub to process an uploaded SARIF file ([a578c09](https://github.com/this-is-tobi/github-workflows/commit/a578c0941ebe2daf0ba384bcf66353bb814cf15f))
* **test-helm:** create the kind cluster only when there is a chart to install ([e4b6473](https://github.com/this-is-tobi/github-workflows/commit/e4b64730bbb61782ed32c0a9f3ded73c1c878882))
* **workflows:** build helm-docs with the Go the runner already has ([fdab90a](https://github.com/this-is-tobi/github-workflows/commit/fdab90ab59cb8978438e4d025f1adf9c3ad9202e))


### Dependencies

* **deps:** update actions/setup-python to v7.1.0 ([96da8d8](https://github.com/this-is-tobi/github-workflows/commit/96da8d8091fe9404a97f8b078af0c696bfec8208))
* **deps:** update github/codeql-action to v4.39.1 ([3b0eac6](https://github.com/this-is-tobi/github-workflows/commit/3b0eac67eeab2bce0955fef976342721c70816aa))

## [0.43.1](https://github.com/this-is-tobi/github-workflows/compare/v0.43.0...v0.43.1) (2026-10-17)


### Bug Fixes

* **release-app:** accept a release commit an earlier run already tagged ([c2c457c](https://github.com/this-is-tobi/github-workflows/commit/c2c457cf694dd7192e49e6130028f2db5baea37f))
* **release-helm:** create no release when CREATE_GITHUB_RELEASE is off ([f174948](https://github.com/this-is-tobi/github-workflows/commit/f174948b1123995355372ffaefb642b9d505e8f2))
* **workflows:** keep the credential only where it is used ([f1edd5e](https://github.com/this-is-tobi/github-workflows/commit/f1edd5e8d9112b4a6592ee9e85ec0d7dfe2de8eb))

## [0.43.0](https://github.com/this-is-tobi/github-workflows/compare/v0.42.1...v0.43.0) (2026-10-16)


### Features

* **scan-zizmor:** add a reusable workflow auditing workflows with zizmor ([3ba4176](https://github.com/this-is-tobi/github-workflows/commit/3ba417687a240e39af7e576ee540e94f4537f8a3))


### Bug Fixes

* **release-go:** build without the Go cache ([63e7d87](https://github.com/this-is-tobi/github-workflows/commit/63e7d87f9ef415f93062a32b11e00df91f593d52))
* **workflows:** declare persist-credentials on every checkout ([29cd2c3](https://github.com/this-is-tobi/github-workflows/commit/29cd2c307865782b5b8b7b5ec1d61cf0fe21d9b7))
* **workflows:** run caller-supplied commands through env and eval ([8e6ee0a](https://github.com/this-is-tobi/github-workflows/commit/8e6ee0abb745a969fae2f68058d045028db46752))


### Dependencies

* **deps:** update github/codeql-action to v4.39.0 ([1e88004](https://github.com/this-is-tobi/github-workflows/commit/1e8800456a8152b89767202c3f6a367d0e68acf5))

## [0.42.1](https://github.com/this-is-tobi/github-workflows/compare/v0.42.0...v0.42.1) (2026-10-13)


### Dependencies

* **deps:** update actions/create-github-app-token to v3.3.0 ([4f7a2de](https://github.com/this-is-tobi/github-workflows/commit/4f7a2def2af06e36f0939bbd665f6280dd5afe33))
* **deps:** update goreleaser/goreleaser-action to v7.3.0 ([f252cd4](https://github.com/this-is-tobi/github-workflows/commit/f252cd433ebe52349247cf75ab910858ad7e3ccb))
* **deps:** update ossf/scorecard-action to v2.5.0 ([0f943ec](https://github.com/this-is-tobi/github-workflows/commit/0f943ecebf5155de79d4df1f32ecdf96d650ae05))

## [0.42.0](https://github.com/this-is-tobi/github-workflows/compare/v0.41.0...v0.42.0) (2026-10-11)


### ⚠ BREAKING CHANGES

* **release-helm:** the OCI channel no longer pushes over a chart version that is already in the registry. The run fails instead, before any chart is pushed. Set SKIP_EXISTING to leave such versions alone and publish the others.

### Features

* **release-helm:** skip or refuse a chart version that is already published ([387a6d9](https://github.com/this-is-tobi/github-workflows/commit/387a6d9e38567d34ca1e30834b1b992c28333093))


### Bug Fixes

* **release-helm:** refresh the index of the classic channel ([7272dde](https://github.com/this-is-tobi/github-workflows/commit/7272dde67a59527077c55587bde2a530649a3987))


### Dependencies

* **deps:** update golang.org/x/vuln/cmd/govulncheck to v1.9.0 ([12bf7f7](https://github.com/this-is-tobi/github-workflows/commit/12bf7f706f023af10d7588a01dea1092d6f21278))
* **deps:** update helm/chart-testing-action to v2.9.0 ([67bee28](https://github.com/this-is-tobi/github-workflows/commit/67bee280baca15978380bb767df6db06ed47d19f))

## [0.41.0](https://github.com/this-is-tobi/github-workflows/compare/v0.40.1...v0.41.0) (2026-10-08)


### ⚠ BREAKING CHANGES

* **release-helm-local:** a run that pushes a chart version already in the registry now fails. Set ALLOW_OVERWRITE: true to keep replacing it.

### Features

* **release-helm-local:** refuse to push over a published chart version ([19c1815](https://github.com/this-is-tobi/github-workflows/commit/19c1815a272d1db171e740936bbda4d1300e30ee))

## [0.40.1](https://github.com/this-is-tobi/github-workflows/compare/v0.40.0...v0.40.1) (2026-10-08)


### Dependencies

* **deps:** update actions/setup-node to v7.1.0 ([442ee0b](https://github.com/this-is-tobi/github-workflows/commit/442ee0b0473e06271d40bdcb1ea803b1452d9bd5))
* **deps:** update github/codeql-action to v4.38.3 ([528750b](https://github.com/this-is-tobi/github-workflows/commit/528750bc13ec4ac2c6fa3dc99bcdcace1be68e5b))

## [0.40.0](https://github.com/this-is-tobi/github-workflows/compare/v0.39.0...v0.40.0) (2026-10-07)


### Features

* **release-app:** assert release-please's anchor and skip an identical prerelease branch ([086d8fd](https://github.com/this-is-tobi/github-workflows/commit/086d8fdd39d8f395c9cffd9c851a3de6d5ba8499))
* **sync-prerelease-branch:** settle release-file conflicts and anchor release-please ([636babe](https://github.com/this-is-tobi/github-workflows/commit/636babe9d93b8696a44a7b0e6dc6f26b23935938))


### Dependencies

* **deps:** update actions/download-artifact to v8.0.2 ([1191cc1](https://github.com/this-is-tobi/github-workflows/commit/1191cc1a8c3068e2178f23aa20cbe0a54168d370))
* **deps:** update actions/upload-artifact to v7.0.2 ([1e96fa2](https://github.com/this-is-tobi/github-workflows/commit/1e96fa2040cb2f00e75518655171ccd88fd5a1e0))

## [0.39.0](https://github.com/this-is-tobi/github-workflows/compare/v0.38.0...v0.39.0) (2026-10-06)


### Features

* **build-oci-artifact:** push a tar archive as a single-layer OCI artifact ([4af3e69](https://github.com/this-is-tobi/github-workflows/commit/4af3e69c50e9e3c561c25be5917ed6f9f171089b))


### Bug Fixes

* **build-oci-artifact:** accept only an archive that lists at least one entry ([745ac80](https://github.com/this-is-tobi/github-workflows/commit/745ac80846b6c702777622ca23305102cbc1f02d))


### Dependencies

* **deps:** update helm/kind-action to v1.15.1 ([da8dc8f](https://github.com/this-is-tobi/github-workflows/commit/da8dc8fba70861e7fcabd5676b69d34cfb4b7eb8))

## [0.38.0](https://github.com/this-is-tobi/github-workflows/compare/v0.37.0...v0.38.0) (2026-10-03)


### Features

* **release-helm-local:** accept a CHART_PATH for charts not named after their directory ([a85105b](https://github.com/this-is-tobi/github-workflows/commit/a85105bce4e6c6c76d80091b8f53de4ebcfb02bd))
* **update-helm-chart:** accept a CHART_PATH and read the chart name from Chart.yaml ([fefccc7](https://github.com/this-is-tobi/github-workflows/commit/fefccc7339fe5452146702b8c31c58e7c406cc3b))


### Bug Fixes

* **scan-govulncheck:** read the report where it was written when WORKING_DIRECTORY is set ([d7561dc](https://github.com/this-is-tobi/github-workflows/commit/d7561dc437f087e466341dbac8ad58ef73721f38))

## [0.37.0](https://github.com/this-is-tobi/github-workflows/compare/v0.36.0...v0.37.0) (2026-10-02)


### Features

* **sync-prerelease-branch:** push with a GitHub App token when one is supplied ([f0941b5](https://github.com/this-is-tobi/github-workflows/commit/f0941b5b8b426ee18f1b71d42661f94f3a820b8c))


### Dependencies

* **deps:** update anchore/sbom-action to v0.24.3 ([485848e](https://github.com/this-is-tobi/github-workflows/commit/485848ee538bd9e0a88beb2b8f1c5d6e3a76d669))

## [0.36.0](https://github.com/this-is-tobi/github-workflows/compare/v0.35.0...v0.36.0) (2026-09-30)


### Features

* **scan-scorecard:** audit supply-chain practices with OpenSSF Scorecard ([da261cf](https://github.com/this-is-tobi/github-workflows/commit/da261cf9718152ca7f363e4c70c3d56c4a2e0e5b))


### Dependencies

* **deps:** update sonarsource/sonarqube-scan-action to v8.3.0 ([793a070](https://github.com/this-is-tobi/github-workflows/commit/793a07090be5bd35e76d69b4f216da23fcc51822))

## [0.35.0](https://github.com/this-is-tobi/github-workflows/compare/v0.34.0...v0.35.0) (2026-09-27)


### Features

* **classify-changes:** sort a pull request's changed files into what each gate reads ([34ea78a](https://github.com/this-is-tobi/github-workflows/commit/34ea78affbc2eb89a2985526683b3fc27b96cf4a))


### Bug Fixes

* **test-helm:** ct install diffs against the branch the pull request merges into ([9b96f88](https://github.com/this-is-tobi/github-workflows/commit/9b96f889c3536cf9c042c6333bf08ee61d1f0011))


### Dependencies

* **deps:** update github/codeql-action to v4.38.2 ([27abd14](https://github.com/this-is-tobi/github-workflows/commit/27abd144096e57ba65c719f1cb01507e1551a441))

## [0.34.0](https://github.com/this-is-tobi/github-workflows/compare/v0.33.0...v0.34.0) (2026-09-23)


### Features

* **build-docker:** stamp the standard OCI labels and annotations ([70384d8](https://github.com/this-is-tobi/github-workflows/commit/70384d8876990ba9ed1a2e4d5d71f13612f9eb75))
* **check-jobs:** aggregate every job result into the check a ruleset requires ([38e315a](https://github.com/this-is-tobi/github-workflows/commit/38e315a990e1ace3069f11111ae39e14c38e1086))


### Dependencies

* **deps:** update bufbuild/buf-action to v1.6.0 ([2cd6c0f](https://github.com/this-is-tobi/github-workflows/commit/2cd6c0f360b35dd5d1c44259a7f297d201ffaaea))
* **deps:** update ubuntu to v26 ([ffcd830](https://github.com/this-is-tobi/github-workflows/commit/ffcd83082ab2e887abedd6d7b76f93a54c15209f))

## [0.33.0](https://github.com/this-is-tobi/github-workflows/compare/v0.32.1...v0.33.0) (2026-09-19)


### Features

* **release-app:** assert a merged release pull request becomes a tag ([51d4c08](https://github.com/this-is-tobi/github-workflows/commit/51d4c086c3d153b9980748718bc2e942185155c8))


### Bug Fixes

* **helm:** helm-docs is built from source at a pinned version, not pulled from a tag ([98c01aa](https://github.com/this-is-tobi/github-workflows/commit/98c01aa41f33e52445567df6421d4d678613bd86))


### Dependencies

* **deps:** update github/codeql-action to v4.38.1 ([3126c13](https://github.com/this-is-tobi/github-workflows/commit/3126c13bcb5d8bfa42c95ee4f448d3fa4e0244e9))

## [0.32.1](https://github.com/this-is-tobi/github-workflows/compare/v0.32.0...v0.32.1) (2026-09-17)


### Dependencies

* **deps:** update docker/build-push-action to v7.4.0 ([007e027](https://github.com/this-is-tobi/github-workflows/commit/007e027ddf8bd7870fba56510da7536edfc41d01))
* **deps:** update docker/setup-buildx-action to v4.4.1 ([a03d0cc](https://github.com/this-is-tobi/github-workflows/commit/a03d0ccb2051cc9274b190c3004be52c684f58e2))
* **deps:** update docker/setup-qemu-action to v4.4.0 ([99eefdb](https://github.com/this-is-tobi/github-workflows/commit/99eefdbe3133e2bb0b60c4453e92161c0460b365))
* **deps:** update sonarsource/sonarqube-scan-action to v8.2.2 ([e549056](https://github.com/this-is-tobi/github-workflows/commit/e549056e0c3d1f476ca5855cfedd59bd81ddeb5c))

## [0.32.0](https://github.com/this-is-tobi/github-workflows/compare/v0.31.2...v0.32.0) (2026-09-11)


### Features

* **release-helm-local:** surface the digests of the charts it pushed ([6e57034](https://github.com/this-is-tobi/github-workflows/commit/6e57034bfa8396573b14a543dd61e6ac232b5a9a))


### Bug Fixes

* **renovate:** drop lookahead RE2 can't compile from the non-Go regex ([8b417a2](https://github.com/this-is-tobi/github-workflows/commit/8b417a2969c5ff3575d8f60c43154a7fd72dc192)), closes [#158](https://github.com/this-is-tobi/github-workflows/issues/158)

## [0.31.2](https://github.com/this-is-tobi/github-workflows/compare/v0.31.1...v0.31.2) (2026-09-10)


### Bug Fixes

* **scan-govulncheck:** restore the v prefix go install needs ([b693a6b](https://github.com/this-is-tobi/github-workflows/commit/b693a6b8ec23fe09ccc96fb5e2a4899a6b14331f))

## [0.31.1](https://github.com/this-is-tobi/github-workflows/compare/v0.31.0...v0.31.1) (2026-09-10)


### Dependencies

* **deps:** update github/codeql-action to v4.38.0 ([4519f70](https://github.com/this-is-tobi/github-workflows/commit/4519f704d952ca5cbfd92a834d3e41031f17ba8b))
* **deps:** update golang.org/x/vuln/cmd/govulncheck to v1.8.0 ([d01f9e6](https://github.com/this-is-tobi/github-workflows/commit/d01f9e627ac55f62ba0d82f4541d3a97b437e1e5))

## [0.31.0](https://github.com/this-is-tobi/github-workflows/compare/v0.30.5...v0.31.0) (2026-09-04)


### Features

* **workflows:** release-app exposes release-please's monorepo outputs ([bb35c0b](https://github.com/this-is-tobi/github-workflows/commit/bb35c0b18cf611957d24ddbdead76e118f7a56de))

## [0.30.5](https://github.com/this-is-tobi/github-workflows/compare/v0.30.4...v0.30.5) (2026-09-04)


### Bug Fixes

* **workflows:** a run: step is bash, and only the runner was saying so ([921db91](https://github.com/this-is-tobi/github-workflows/commit/921db91077e6f8127ddb0ac2c0abc00c2b486eb1))

## [0.30.4](https://github.com/this-is-tobi/github-workflows/compare/v0.30.3...v0.30.4) (2026-09-02)


### Bug Fixes

* **scan-govulncheck:** report findings again - go run masked the tool's exit code ([f1db6af](https://github.com/this-is-tobi/github-workflows/commit/f1db6afc96ee9f7a1c55e27ab528e47ab0823342))


### Dependencies

* **deps:** update helm/kind-action to v1.15.0 ([3bd2f2c](https://github.com/this-is-tobi/github-workflows/commit/3bd2f2c21805b43b817c69df6bbf8365851f24f6))

## [0.30.3](https://github.com/this-is-tobi/github-workflows/compare/v0.30.2...v0.30.3) (2026-09-01)


### Bug Fixes

* **test-go:** normalise the coverage profile path before uploading it ([aa9d30c](https://github.com/this-is-tobi/github-workflows/commit/aa9d30c11c2ecc568d16e9dfdaef9bdec459b333))

## [0.30.2](https://github.com/this-is-tobi/github-workflows/compare/v0.30.1...v0.30.2) (2026-09-01)


### Bug Fixes

* **test-go,test-vitest:** detect test files without a pipeline ([e0472dd](https://github.com/this-is-tobi/github-workflows/commit/e0472ddcd42880270782f60c2ec4b23bdb24cf8b))

## [0.30.1](https://github.com/this-is-tobi/github-workflows/compare/v0.30.0...v0.30.1) (2026-09-01)


### Bug Fixes

* **lint-commits:** generate the commitlint config as CommonJS ([14dd8b8](https://github.com/this-is-tobi/github-workflows/commit/14dd8b8474b573290c7d9f8a6525aea44ce27cb3))


### Dependencies

* **deps:** update docker/setup-qemu-action to v4.3.0 ([4ab677b](https://github.com/this-is-tobi/github-workflows/commit/4ab677b8f0c93e0af5254825d9215c6e06cea7a4))

## [0.30.0](https://github.com/this-is-tobi/github-workflows/compare/v0.29.0...v0.30.0) (2026-08-31)


### Features

* **attest-go:** add SLSA provenance, SBOM and cosign signing for Go releases ([008bb25](https://github.com/this-is-tobi/github-workflows/commit/008bb25db5301a694a049cb6e17c80e118c0ddb1))
* **release-app:** expose the created release's tag as an output ([75d1746](https://github.com/this-is-tobi/github-workflows/commit/75d1746094fed3834e5908932cedad1aa20f0474))
* **release-npm:** add SLSA provenance signing support ([f74dbef](https://github.com/this-is-tobi/github-workflows/commit/f74dbef9e96cf54c90d70fa3dec89117669ae7f7))

## [0.29.0](https://github.com/this-is-tobi/github-workflows/compare/v0.28.0...v0.29.0) (2026-08-31)


### Features

* **scan-govulncheck:** scan a Go module for known vulnerabilities ([3d8cf2d](https://github.com/this-is-tobi/github-workflows/commit/3d8cf2dcdbd533f6420a6a26f45510c245bead57))

## [0.28.0](https://github.com/this-is-tobi/github-workflows/compare/v0.27.0...v0.28.0) (2026-08-29)


### Features

* **lint-go:** gofmt, go vet and golangci-lint over a Go module ([d5cf995](https://github.com/this-is-tobi/github-workflows/commit/d5cf995f788e84ecca26aaea19d4a146d0abf43d))
* **lint-proto:** buf lint, format and breaking-change detection ([f0b7207](https://github.com/this-is-tobi/github-workflows/commit/f0b7207d11c7c17bf019e7774e196b83fa00bc84))
* **release-go:** build and publish a Go project with GoReleaser ([37e0ba5](https://github.com/this-is-tobi/github-workflows/commit/37e0ba59abff9eaf7297f6b46b7a3ea8b921a39e))
* **test-go:** test a Go module across operating systems and build tags ([2b9593a](https://github.com/this-is-tobi/github-workflows/commit/2b9593a102a995fe721e1e74e9a0a3de56407e05))


### Code Refactoring

* **go:** split building from releasing, and let the release authenticate ([2bc6416](https://github.com/this-is-tobi/github-workflows/commit/2bc641617b4e33363c87cbf2168b838545acd889))


### Dependencies

* **deps:** update github/codeql-action to v4.37.9 ([72b826b](https://github.com/this-is-tobi/github-workflows/commit/72b826b54b92fd523e79e4233159c741db7ac65e))

## [0.27.0](https://github.com/this-is-tobi/github-workflows/compare/v0.26.3...v0.27.0) (2026-08-25)


### Features

* **update-helm-chart:** let local mode push as the configured App ([c2cecf4](https://github.com/this-is-tobi/github-workflows/commit/c2cecf46856ac8454db896890cdb906ac0238de9))


### Bug Fixes

* **scan-gitleaks:** bound the scan to the checked-out ref ([fce4fb7](https://github.com/this-is-tobi/github-workflows/commit/fce4fb797d0a2cf9e5440982b2e7cd4c68d5904c))
* **workflows:** point the security tab link at the ref the alerts are on ([bd00519](https://github.com/this-is-tobi/github-workflows/commit/bd005196d0627612ddb53affd750cf8e6786221c))

## [0.26.3](https://github.com/this-is-tobi/github-workflows/compare/v0.26.2...v0.26.3) (2026-08-21)


### Dependencies

* **deps:** update docker/setup-buildx-action to v4.3.0 ([85f6de0](https://github.com/this-is-tobi/github-workflows/commit/85f6de059171236e1b92ab13ce866d22952271d1))
* **deps:** update github/codeql-action to v4.37.8 ([5616492](https://github.com/this-is-tobi/github-workflows/commit/5616492753a2ecce40731b7505c8975c64948ad1))

## [0.26.2](https://github.com/this-is-tobi/github-workflows/compare/v0.26.1...v0.26.2) (2026-08-16)


### Dependencies

* **deps:** update browser-actions/setup-chrome to v2.2.0 ([6577cbf](https://github.com/this-is-tobi/github-workflows/commit/6577cbf3714c1258755963c188ef1e24505d5d9a))

## [0.26.1](https://github.com/this-is-tobi/github-workflows/compare/v0.26.0...v0.26.1) (2026-08-15)


### Dependencies

* **deps:** update github/codeql-action to v4.37.7 ([2222138](https://github.com/this-is-tobi/github-workflows/commit/22221384490db4d06343f70de5e73bccd9120c5a))

## [0.26.0](https://github.com/this-is-tobi/github-workflows/compare/v0.25.0...v0.26.0) (2026-08-11)


### Features

* **release-helm:** publish through the classic channel by default ([e711215](https://github.com/this-is-tobi/github-workflows/commit/e711215b6ff23d93980dffb6f09a48e22ebccb65))
* **sync-prerelease-branch:** own the prerelease synchronisation in a dedicated workflow ([e9d0fe3](https://github.com/this-is-tobi/github-workflows/commit/e9d0fe3cf762c708e50e373e8e0d282f4ec225e9))
* **update-helm-chart:** add 'auto' upgrade type deriving the bump from appVersion ([ac09e0c](https://github.com/this-is-tobi/github-workflows/commit/ac09e0cd97002c5a33408dc2cce646a5c7722785))
* **update-helm-chart:** make 'auto' the default upgrade type ([f0b7858](https://github.com/this-is-tobi/github-workflows/commit/f0b7858b205a49b06e0f1b088e68507a58f940d4))


### Bug Fixes

* **release-npm:** harden token handling and repair the yarn cache path ([cf268fc](https://github.com/this-is-tobi/github-workflows/commit/cf268fc4ed2cf4c17f5f6e8524a412ab1d9842d9))
* **security:** route inputs through env and harden credential handling ([1afc5fd](https://github.com/this-is-tobi/github-workflows/commit/1afc5fdb2111faacff388875ace651064ce56694))
* **sync-prerelease-branch:** make the bootstrap reachable on a shallow clone ([a2b35a9](https://github.com/this-is-tobi/github-workflows/commit/a2b35a9f5dc3f29d573c28b9c7d4af366d8061e7))
* **update-helm-chart:** parse back any prerelease identifier the validation accepts ([95c6962](https://github.com/this-is-tobi/github-workflows/commit/95c6962a305f96525afb700fbb6a7b90cfbd7776))

## [0.25.0](https://github.com/this-is-tobi/github-workflows/compare/v0.24.0...v0.25.0) (2026-08-09)


### Features

* **release-helm:** sign and attest charts on both distribution channels ([279c3dc](https://github.com/this-is-tobi/github-workflows/commit/279c3dce027589c57ffc3ef5b95e94ee2a819e6a))

## [0.24.0](https://github.com/this-is-tobi/github-workflows/compare/v0.23.0...v0.24.0) (2026-08-08)


### Features

* **release-helm:** make the OCI push an opt-in distribution channel ([7fb32b3](https://github.com/this-is-tobi/github-workflows/commit/7fb32b37f439ac350d1023b5965538068b600a7a))

## [0.23.0](https://github.com/this-is-tobi/github-workflows/compare/v0.22.4...v0.23.0) (2026-08-08)


### Features

* **release-app:** support repositories with immutable releases ([fd458f8](https://github.com/this-is-tobi/github-workflows/commit/fd458f85e1ace142b43b57d33b6c8bfe2117587d))

## [0.22.4](https://github.com/this-is-tobi/github-workflows/compare/v0.22.3...v0.22.4) (2026-08-08)


### Code Refactoring

* **clean-cache:** move container image cleanup to clean-images.yml ([d4f6c6b](https://github.com/this-is-tobi/github-workflows/commit/d4f6c6bb9c9740ec25d67c48073051abeee1a745))
* **update-helm-chart:** move cross-repository dispatch to its own workflow ([a090325](https://github.com/this-is-tobi/github-workflows/commit/a09032567a64a3cc0e520b024e8468afd5b5f729))

## [0.22.3](https://github.com/this-is-tobi/github-workflows/compare/v0.22.2...v0.22.3) (2026-08-07)


### Bug Fixes

* **release-app:** neutralize checkout's credential before the manifest-sync push ([da59096](https://github.com/this-is-tobi/github-workflows/commit/da59096681f553818c72a58ef64458ec58af74c1))
* **release-app:** unshallow before rebasing the prerelease branch onto the release branch ([4f9b29c](https://github.com/this-is-tobi/github-workflows/commit/4f9b29c8a4ac623eeee61d10312254b0a8151e58))
* **update-helm-chart:** drop the skip-ci marker from the local-mode chart-bump commit ([05bd83a](https://github.com/this-is-tobi/github-workflows/commit/05bd83a416d9779940d4c439e0341c4ca68d5927))
* **update-helm-chart:** pass --ref explicitly in caller-mode dispatch ([0397d73](https://github.com/this-is-tobi/github-workflows/commit/0397d737bbaf1d74895fe9532e819878e698a666))

## [0.22.2](https://github.com/this-is-tobi/github-workflows/compare/v0.22.1...v0.22.2) (2026-08-07)


### Code Refactoring

* **build-docker:** drop built-in attestation, compose explicitly ([f7f4aa7](https://github.com/this-is-tobi/github-workflows/commit/f7f4aa7251bb0ee7a5015fb0d27231f4670b01bb))
* **release-helm:** split local-mode release into a dedicated workflow ([46256e5](https://github.com/this-is-tobi/github-workflows/commit/46256e5ca48462651b1b6aff10309b0859bccc75))


### Dependencies

* **deps:** update actions/attest-build-provenance to v4.2.2 ([770496f](https://github.com/this-is-tobi/github-workflows/commit/770496fac9e278950dd39544d3e7ff5de86d2ad4))

## [0.22.1](https://github.com/this-is-tobi/github-workflows/compare/v0.22.0...v0.22.1) (2026-08-06)


### Bug Fixes

* **lint-helm:** stop hardcoding 'charts' as the helm-docs scan directory ([ceaa55f](https://github.com/this-is-tobi/github-workflows/commit/ceaa55fcb57c1740564e3babaacfbe71f3d47511))

## [0.22.0](https://github.com/this-is-tobi/github-workflows/compare/v0.21.0...v0.22.0) (2026-08-06)


### Features

* **auth:** support GitHub App tokens and gate automerge explicitly ([5019093](https://github.com/this-is-tobi/github-workflows/commit/5019093b4b5f77122b6a8a63ecf09e0627598883))


### Bug Fixes

* **workflows:** close injection and integrity gaps found by security review ([bf07c4e](https://github.com/this-is-tobi/github-workflows/commit/bf07c4ea1892afdfe35037adfdabd3008d547e35))
* **workflows:** quote shell expansions and enforce shellcheck ([d7c23cf](https://github.com/this-is-tobi/github-workflows/commit/d7c23cfe2ada4f2c9308f2d8b2901f223932746f))


### Dependencies

* **deps:** update actions/attest to v4.2.2 ([172029b](https://github.com/this-is-tobi/github-workflows/commit/172029b2ea207462d75b674d3b0a5530581712ca))
* **deps:** update dorny/paths-filter to v4.0.3 ([276ddd5](https://github.com/this-is-tobi/github-workflows/commit/276ddd52518b3c07cf4f1e9d9ab23e14e5098284))
* **deps:** update sonarsource/sonarqube-quality-gate-action to v1.2.1 ([00402b1](https://github.com/this-is-tobi/github-workflows/commit/00402b13a55ebcef540dce4ac14b3d5a6f4a34a9))

## [0.21.0](https://github.com/this-is-tobi/github-workflows/compare/v0.20.0...v0.21.0) (2026-08-04)


### Features

* **attest-docker:** attest SBOMs with cosign instead of actions/attest ([24ba84e](https://github.com/this-is-tobi/github-workflows/commit/24ba84e7a51ec99ca6756d1e3b21bbc0ad16b7b3))


### Bug Fixes

* **workflows:** make FAIL_ON_ERROR actually gate in the remaining workflows ([be0a05a](https://github.com/this-is-tobi/github-workflows/commit/be0a05ac83089086146f8c19418468eeb1aa043c))

## [0.20.0](https://github.com/this-is-tobi/github-workflows/compare/v0.19.1...v0.20.0) (2026-08-04)


### Features

* **build-docker:** allow callers to choose the buildx cache export mode ([f365fc1](https://github.com/this-is-tobi/github-workflows/commit/f365fc12e21be5a63957bc0928610f52fa8581a9))


### Bug Fixes

* **attest-docker:** keep provenance when the SBOM cannot be attested ([3d05b59](https://github.com/this-is-tobi/github-workflows/commit/3d05b598a47c64970c2759c197d6c23568408220))

## [0.19.1](https://github.com/this-is-tobi/github-workflows/compare/v0.19.0...v0.19.1) (2026-08-04)


### Bug Fixes

* **scan-trivy:** keep large reports from wiping the step summary ([d6661e4](https://github.com/this-is-tobi/github-workflows/commit/d6661e43226e1e2fe413265b82051b337fa86e62))

## [0.19.0](https://github.com/this-is-tobi/github-workflows/compare/v0.18.1...v0.19.0) (2026-08-04)


### Features

* **scan-trivy:** allow callers to raise the scan timeout ([d907571](https://github.com/this-is-tobi/github-workflows/commit/d9075716ee1a04ff7fd7e6d8cbca02557e8c43b3))

## [0.18.1](https://github.com/this-is-tobi/github-workflows/compare/v0.18.0...v0.18.1) (2026-08-04)


### Bug Fixes

* **scan-trivy:** make FAIL_ON_ERROR actually gate the job ([6b8de73](https://github.com/this-is-tobi/github-workflows/commit/6b8de735b3911a460f86f9169bd0f6c4ae4f42b2))


### Dependencies

* **deps:** update github/codeql-action to v4.37.6 ([fa9d04f](https://github.com/this-is-tobi/github-workflows/commit/fa9d04fef4b186ec161cc4eed9546fa97e7f180c))

## [0.18.0](https://github.com/this-is-tobi/github-workflows/compare/v0.17.1...v0.18.0) (2026-08-04)


### Features

* **scan-trivy:** allow callers to name a Trivy ignore file ([2eee324](https://github.com/this-is-tobi/github-workflows/commit/2eee324bf6d926d67bd17640b72296b474c696cb))

## [0.17.1](https://github.com/this-is-tobi/github-workflows/compare/v0.17.0...v0.17.1) (2026-08-04)


### Bug Fixes

* **test-docker:** resolve the registry-login condition outside the step if ([7e2d8f2](https://github.com/this-is-tobi/github-workflows/commit/7e2d8f277ccfec98e136f43d0d976dcc4111a748))

## [0.17.0](https://github.com/this-is-tobi/github-workflows/compare/v0.16.1...v0.17.0) (2026-08-04)


### Features

* **docker:** add image testing, cosign signing and scan gating ([ec9bb77](https://github.com/this-is-tobi/github-workflows/commit/ec9bb777cab2d088c363834b9d5f174d41e12181))

## [0.16.1](https://github.com/this-is-tobi/github-workflows/compare/v0.16.0...v0.16.1) (2026-08-04)


### Bug Fixes

* **build-docker:** stop the digest merge picking up other images ([c990871](https://github.com/this-is-tobi/github-workflows/commit/c990871110722ca6ca252f9cf295cc696dad2b53))

## [0.16.0](https://github.com/this-is-tobi/github-workflows/compare/v0.15.4...v0.16.0) (2026-08-03)


### Features

* **build-docker:** allow building an image without pushing it ([66298d4](https://github.com/this-is-tobi/github-workflows/commit/66298d43a93d8e02466c92b02c8169c9b7b368f6))
* **scan-trivy:** allow scanning a local image tarball artifact ([79c9db7](https://github.com/this-is-tobi/github-workflows/commit/79c9db72a8e24863ff039e5a0404290d38cd0398))
* **test-kube-deployment:** allow loading local image tarball artifacts ([74ee6ba](https://github.com/this-is-tobi/github-workflows/commit/74ee6ba426408b801f35208a7aa6047f7f77e21b))


### Bug Fixes

* **scan-trivy:** keep the job green when a scan produces no report ([66d48ac](https://github.com/this-is-tobi/github-workflows/commit/66d48ac3c3f294f09b6505152b5b7ba706321151))
* **test-kube-deployment:** load images into the right kind cluster ([e4be841](https://github.com/this-is-tobi/github-workflows/commit/e4be841fe373731b7d14c2f56a031c5792732b15))


### Dependencies

* **deps:** update github/codeql-action to v4.37.5 ([6755565](https://github.com/this-is-tobi/github-workflows/commit/67555655db0a31b15073bd7ccfbdeea9b4e4cf1e))

## [0.15.4](https://github.com/this-is-tobi/github-workflows/compare/v0.15.3...v0.15.4) (2026-08-01)


### Dependencies

* **deps:** update actions/attest to v4.2.1 ([0fa8e96](https://github.com/this-is-tobi/github-workflows/commit/0fa8e96f381f8dd4aab91201c80ff5c507ac2385))
* **deps:** update docker/login-action to v4.6.0 ([4753f22](https://github.com/this-is-tobi/github-workflows/commit/4753f224d965bcff4f25c8e81e244de5a64935dd))
* **deps:** update github/codeql-action to v4.37.4 ([527c695](https://github.com/this-is-tobi/github-workflows/commit/527c695d07b9634fa413ad5724f9d418541920df))

## [0.15.3](https://github.com/this-is-tobi/github-workflows/compare/v0.15.2...v0.15.3) (2026-07-25)


### Bug Fixes

* **deps:** update docker/login-action to v4.5.1 ([de8c181](https://github.com/this-is-tobi/github-workflows/commit/de8c1812987aa70aed00b41471e732fc41d3d420))

## [0.15.2](https://github.com/this-is-tobi/github-workflows/compare/v0.15.1...v0.15.2) (2026-07-23)


### Bug Fixes

* **deps:** update docker/login-action to v4.5.0 ([8cfcdf7](https://github.com/this-is-tobi/github-workflows/commit/8cfcdf78745496755038d966c5c475662ce568e4))

## [0.15.1](https://github.com/this-is-tobi/github-workflows/compare/v0.15.0...v0.15.1) (2026-07-23)


### Bug Fixes

* **deps:** update actions/attest to v4.2.0 ([50028d7](https://github.com/this-is-tobi/github-workflows/commit/50028d7429c2e47b01d40a566137a9ccc25aafad))
* **deps:** update actions/checkout to v7.0.1 ([3a55390](https://github.com/this-is-tobi/github-workflows/commit/3a55390478ed662623722aabc685943a57987053))
* **deps:** update actions/labeler to v6.2.0 ([b96e549](https://github.com/this-is-tobi/github-workflows/commit/b96e549657c4acc7b431d68915a0c30b91aba9f3))
* **deps:** update actions/labeler to v7 ([62f68c3](https://github.com/this-is-tobi/github-workflows/commit/62f68c3bd146f1757a2ec5ffe4e66bb8d6f15259))
* **deps:** update actions/setup-node to v6.5.0 ([34c1007](https://github.com/this-is-tobi/github-workflows/commit/34c1007062055c640ab8148e5fd893c77aa52798))
* **deps:** update actions/setup-node to v7 ([6381c6c](https://github.com/this-is-tobi/github-workflows/commit/6381c6c27ad023bfcb5435ff1b21533203361aea))
* **deps:** update actions/setup-python to v7 ([666aa34](https://github.com/this-is-tobi/github-workflows/commit/666aa347f07191b9cea50105fa87e6a6377fe5af))
* **deps:** update docker/login-action to v4.4.0 ([20603e7](https://github.com/this-is-tobi/github-workflows/commit/20603e7fcf9643f41a43a7f688d4e448c95699cb))
* **deps:** update docker/metadata-action to v6.2.0 ([40f326f](https://github.com/this-is-tobi/github-workflows/commit/40f326fa4688556ee006c6a2621063f65ab8856c))
* **deps:** update docker/setup-buildx-action to v4.2.0 ([f4f4ce0](https://github.com/this-is-tobi/github-workflows/commit/f4f4ce099483f1fca21209b2259730d200d0de1f))
* **deps:** update dorny/paths-filter to v4.0.2 ([6217099](https://github.com/this-is-tobi/github-workflows/commit/621709912e110036815f3d63591cd27fced35062))
* **deps:** update github/codeql-action to v4.37.3 ([95f134f](https://github.com/this-is-tobi/github-workflows/commit/95f134fccafe24243c8788067072955adbf059e4))
* **deps:** update python to 3.14 ([44fe58d](https://github.com/this-is-tobi/github-workflows/commit/44fe58d9aeead8c7b03034082e30c4c5aee1b532))
* **deps:** update sigstore/cosign-installer to v4.1.2 ([78d3fb5](https://github.com/this-is-tobi/github-workflows/commit/78d3fb5532d5fb6994cfa2698719861d2d6ceba4))
* **deps:** update sonarsource/sonarqube-scan-action to v8.2.1 ([8184fcd](https://github.com/this-is-tobi/github-workflows/commit/8184fcd0b0dbcb1d9be0665dc5059c03aee86d3b))

## [0.15.0](https://github.com/this-is-tobi/github-workflows/compare/v0.14.0...v0.15.0) (2026-07-22)


### Features

* **scan-gitleaks:** add reusable secret scanning workflow ([1d02d65](https://github.com/this-is-tobi/github-workflows/commit/1d02d6564a3f95815a554f67b8143130d06e8282))

## [0.14.0](https://github.com/this-is-tobi/github-workflows/compare/v0.13.0...v0.14.0) (2026-07-22)


### Features

* **lint-deps:** add reusable dependency-hygiene workflow ([50832fb](https://github.com/this-is-tobi/github-workflows/commit/50832fb71cbdbf2574ac88740f006b62d69ec2a4))


### Bug Fixes

* detect JS package manager/runtime by walking up to the checkout root ([aa0d889](https://github.com/this-is-tobi/github-workflows/commit/aa0d889f614a051e1a6b690974c494dcee13bd4f))
* harmonize JS runtime and package-manager auto-detection ([b72c2c8](https://github.com/this-is-tobi/github-workflows/commit/b72c2c89dd21ffa1356751c8bd89df3ee484185c))
* validate packageManager field type before using it in detection ([f97f93c](https://github.com/this-is-tobi/github-workflows/commit/f97f93c00aca43953af8fa79ed35a5cebcfc3882))

## [0.13.0](https://github.com/this-is-tobi/github-workflows/compare/v0.12.0...v0.13.0) (2026-07-22)


### Features

* **release-helm:** add local mode for monorepo chart publishing ([7d58c96](https://github.com/this-is-tobi/github-workflows/commit/7d58c968d13c9a66e2a45b4843fc10a3717eea13))
* **update-helm-chart:** add local mode with direct commit and version outputs ([4517d9c](https://github.com/this-is-tobi/github-workflows/commit/4517d9ccf2ca5a9986a549ea264935ec53bc4a81))


### Bug Fixes

* correct and harden reusable workflows ([49d93d0](https://github.com/this-is-tobi/github-workflows/commit/49d93d04903ef711e3e3c5375f0c458647b54f44))

## [0.12.0](https://github.com/this-is-tobi/github-workflows/compare/v0.11.0...v0.12.0) (2026-07-16)


### Features

* **attest-docker:** standard SLSA provenance + generic custom predicate ([9e0602f](https://github.com/this-is-tobi/github-workflows/commit/9e0602fd3191ea24b2c95093db52306f55b471b4))

## [0.11.0](https://github.com/this-is-tobi/github-workflows/compare/v0.10.0...v0.11.0) (2026-07-15)


### Features

* **release-npm:** fall back to npm cli for bun trusted publishing ([ccb7e44](https://github.com/this-is-tobi/github-workflows/commit/ccb7e44dbaf7bd13ffe0a99ef2a2cd77f588a4a6))

## [0.10.0](https://github.com/this-is-tobi/github-workflows/compare/v0.9.3...v0.10.0) (2026-07-14)


### Features

* **attest-docker:** add cosign signing and custom provenance predicate support ([0b1a146](https://github.com/this-is-tobi/github-workflows/commit/0b1a146d700142b994108013905d51faa1b44b66))

## [0.9.3](https://github.com/this-is-tobi/github-workflows/compare/v0.9.2...v0.9.3) (2026-07-04)


### Bug Fixes

* **release-npm:** set NPM_CONFIG_TOKEN for bun publish ([d9337ac](https://github.com/this-is-tobi/github-workflows/commit/d9337ac3113678ccaded19d3c96046275ae8a190))

## [0.9.2](https://github.com/this-is-tobi/github-workflows/compare/v0.9.1...v0.9.2) (2026-07-04)


### Bug Fixes

* **clean-cache:** catch multi-tag orphans and sweep their platform images ([2472937](https://github.com/this-is-tobi/github-workflows/commit/24729374e207681ba79d99169c4379276c8b020b))

## [0.9.1](https://github.com/this-is-tobi/github-workflows/compare/v0.9.0...v0.9.1) (2026-07-03)


### Bug Fixes

* **build-docker:** build each arch on its native runner when QEMU is disabled ([5d1c3e3](https://github.com/this-is-tobi/github-workflows/commit/5d1c3e339e7bc43297a2cfb29641720c74f76d01))

## [0.9.0](https://github.com/this-is-tobi/github-workflows/compare/v0.8.0...v0.9.0) (2026-07-02)


### Features

* **build-docker:** add BUILD_SECRETS for BuildKit secret mounts ([1588e62](https://github.com/this-is-tobi/github-workflows/commit/1588e6204d68c8a4bab8a6962aada00905538881))

## [0.8.0](https://github.com/this-is-tobi/github-workflows/compare/v0.7.0...v0.8.0) (2026-07-02)


### Features

* **release-npm:** support OIDC trusted publishing, make NPM_TOKEN optional ([182b3c4](https://github.com/this-is-tobi/github-workflows/commit/182b3c48ab1029d104f15d45be286c51fc28bea5))

## [0.7.0](https://github.com/this-is-tobi/github-workflows/compare/v0.6.0...v0.7.0) (2026-07-02)


### Features

* resolve RUNTIME_VERSION default per-runtime instead of a shared literal ([de22c90](https://github.com/this-is-tobi/github-workflows/commit/de22c90b210aa533618dbb762f64a05c971d4672))


### Bug Fixes

* replace pnpm/action-setup with Corepack to avoid version conflicts ([99fd130](https://github.com/this-is-tobi/github-workflows/commit/99fd13006a4e26b0def4c68ec5db54570d7013cc))

## [0.6.0](https://github.com/this-is-tobi/github-workflows/compare/v0.5.0...v0.6.0) (2026-03-15)


### Features

* **build-docker:** optionally attest images during build ([f6530d4](https://github.com/this-is-tobi/github-workflows/commit/f6530d4b8be66444cc8a9c790f5c9b0f3da88601))

## [0.5.0](https://github.com/this-is-tobi/github-workflows/compare/v0.4.0...v0.5.0) (2026-03-14)


### Features

* **update-helm-chart:** handle auto-merge in called mode ([eb30659](https://github.com/this-is-tobi/github-workflows/commit/eb30659c176f0c22d0524a4269fdfc9753a0e528))

## [0.4.0](https://github.com/this-is-tobi/github-workflows/compare/v0.3.0...v0.4.0) (2026-03-11)


### Features

* **build-docker:** split image attestation in a dedicated workflow ([1e37dba](https://github.com/this-is-tobi/github-workflows/commit/1e37dba454842255187672c72388a855dfb77f45))


### Code Refactoring

* improve security with secret input and scope permissions ([4a8d5fb](https://github.com/this-is-tobi/github-workflows/commit/4a8d5fbf0ab5aae96bc705c1d393ed0378ee9982))

## [0.3.0](https://github.com/this-is-tobi/github-workflows/compare/v0.2.0...v0.3.0) (2026-03-08)


### Features

* **release-app:** handle additional release artifacts from previous upload ([392f77d](https://github.com/this-is-tobi/github-workflows/commit/392f77d301c93495f1887ef9f53e9fc2616d72ce))

## [0.2.0](https://github.com/this-is-tobi/github-workflows/compare/v0.1.0...v0.2.0) (2026-03-08)


### Features

* **build-docker:** handle target, attestation, sbom and cache ([a047915](https://github.com/this-is-tobi/github-workflows/commit/a0479152f80a2a0a7b034e3bfa3384b0789959d1))
* **preview-comment:** add workflow to comment the PR with preview app infos ([ecb6f14](https://github.com/this-is-tobi/github-workflows/commit/ecb6f14d8f254d7dca91b0eb33e435fb5c0b9b51))
* **release-npm:** add new workflow to publish npm packages ([80310a9](https://github.com/this-is-tobi/github-workflows/commit/80310a9e518dc6550ffbf44e4d9c15d0be4540a2))
* **test-kube-deployment:** add workflow to test deployment in kubernetes ([eb306c0](https://github.com/this-is-tobi/github-workflows/commit/eb306c0af34a5179783ff9b6e7831017a14c562c))
* **test-playwright:** add workflow to wrap playwright tests ([5f2f641](https://github.com/this-is-tobi/github-workflows/commit/5f2f6414ec43064e66cbc9575c62aa3d78384323))


### Code Refactoring

* improve security accross all workflows ([3851339](https://github.com/this-is-tobi/github-workflows/commit/3851339ffb5abb203195c59ad78491efb3d785e3))
* **test-vitest:** rename test-js workflow into test-vitest ([a0b90c7](https://github.com/this-is-tobi/github-workflows/commit/a0b90c77a87df22ac7884ae31acd4acfb5f41ad4))

## [0.1.0](https://github.com/this-is-tobi/github-workflows/compare/v0.0.1...v0.1.0) (2026-03-06)


### Features

* add lint-helm workflow ([128a483](https://github.com/this-is-tobi/github-workflows/commit/128a4831f629e877edd42e92267850d5113e6438))
* add lint-js workflow ([f3e4c1e](https://github.com/this-is-tobi/github-workflows/commit/f3e4c1ef28e592f6426408a45c2b010ed051bf86))
* add more / improve existing workflows ([2d3aac4](https://github.com/this-is-tobi/github-workflows/commit/2d3aac49409a79f94b239580690b1b2fac618511))
* add release-helm workflow ([a9a10cc](https://github.com/this-is-tobi/github-workflows/commit/a9a10ccce778624f62dd4a6b4c0b6283dfbe4b33))
* add test-helm workflow ([c0ee06b](https://github.com/this-is-tobi/github-workflows/commit/c0ee06b5302ec0c0ca958def342daa97b82b5e3c))
* add test-js workflow ([a214a1c](https://github.com/this-is-tobi/github-workflows/commit/a214a1c70d6ccd5878bbddf89d29f5257ff13afd))
* add update-helm-chart workflow ([30b37b8](https://github.com/this-is-tobi/github-workflows/commit/30b37b8fe5f77b7aeefc71d544ccec4f4de3f702))
* introduce lint-commits workflow ([2325331](https://github.com/this-is-tobi/github-workflows/commit/2325331a9e27d9d3479f685fb8fd629e1e1953df))


### Bug Fixes

* minor problems in workflows ([a98ff46](https://github.com/this-is-tobi/github-workflows/commit/a98ff46fd6ff603c7198432c94f69f16a18bbe86))
* multiple workflows to work correctly ([2cb49c0](https://github.com/this-is-tobi/github-workflows/commit/2cb49c06817cad891701de65d995038ec8477496))


### Reverts

* (cf803e5) move workflows because of incompatibility ([e208487](https://github.com/this-is-tobi/github-workflows/commit/e208487d24c73e7b200b70d56af251b51ccca20c))


### Code Refactoring

* improve clean-cache workflow ([ed0c855](https://github.com/this-is-tobi/github-workflows/commit/ed0c855e21079e6fef8954dd20553ff567871763))
* improve release-app workflow ([8ddaccb](https://github.com/this-is-tobi/github-workflows/commit/8ddaccb7657a16cc1ae4d25c2b0e060e0d247bd7))
* improve scan-sonarqube workflow ([5262138](https://github.com/this-is-tobi/github-workflows/commit/52621384e7ac0fc0fcf1de11d9e142db15328185))
* improve test-js workflow ([88f5cb4](https://github.com/this-is-tobi/github-workflows/commit/88f5cb42eb7b56e9757cd13f48e2dbb3e793afd7))
* improve workflows permissions ([dfdfab4](https://github.com/this-is-tobi/github-workflows/commit/dfdfab455c50a92eee48b488caa9ee2241b05380))
* move workflows into a dedicated catalog subfolder ([cf803e5](https://github.com/this-is-tobi/github-workflows/commit/cf803e571fada09ff030b2d89b0e777fd737e607))
* pin trivy scan action to a version ([bcb0108](https://github.com/this-is-tobi/github-workflows/commit/bcb0108561c690d2823c4a660c3708147529d23a))
* remove unsed input in clean-cache workflow ([b4900ca](https://github.com/this-is-tobi/github-workflows/commit/b4900ca9ea02a540a6712020ed5f668a2013935d))
* rename docker-build workflow to build-docker ([f1af618](https://github.com/this-is-tobi/github-workflows/commit/f1af61800952d686d5b57984b75e584ca740509b))
* rename preview-app workflow to argocd-preview ([633e8bb](https://github.com/this-is-tobi/github-workflows/commit/633e8bb7d3e0d57634504945d23694f6655b3cef))
* rename release workflow to release-app ([18f88b2](https://github.com/this-is-tobi/github-workflows/commit/18f88b2cec26d7702b4d8b26d51a068bd35608ff))
* update variable name in scan-sonarqube workflow ([46a0513](https://github.com/this-is-tobi/github-workflows/commit/46a0513cf6457f95f8e9da7a12d1ca5321170de8))
* upgrade actions and default inputs versions ([0038bef](https://github.com/this-is-tobi/github-workflows/commit/0038bef63b40ec453deb78f9c4a03fdc6687eddc))
