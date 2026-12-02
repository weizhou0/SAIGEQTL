# Docker builds and validation

Run these commands from the repository root. The Linux images run on Linux
hosts and on macOS through Docker Desktop. Build both CPU architectures for
Intel/AMD systems and Apple Silicon/ARM systems:

```bash
docker buildx build --platform linux/amd64,linux/arm64 \
  -f docker/Dockerfile -t saigeqtl:0.3.6.1-test --load .
```

Multi-platform `--load` requires Docker's containerd image store (the default in
recent Docker Desktop). With a classic image store, build and load one platform
at a time with distinct tags, or export an OCI archive with
`--output type=oci,dest=saigeqtl.oci.tar`.

The build installs the frozen Pixi environment, builds an R source archive,
installs it, runs the genotype packing regression test, and checks all four CLI
help commands. Any installation or regression failure stops the build.

Validate each platform, including the bundled example data:

```bash
for platform in linux/amd64 linux/arm64; do
  docker run --rm --platform "$platform" saigeqtl:0.3.6.1-test \
    bash testing/run_regression_test.sh comprehensive
done
```

Inputs are available at both `/app/extdata/input` and `/usr/local/bin/input`.
Mount user data and outputs and pass absolute paths, for example `-v "$PWD:/data"`
with `--outputPrefix=/data/results/gene_1`.

After validation, a maintainer can publish both architectures together:

```bash
docker buildx build --platform linux/amd64,linux/arm64 \
  -f docker/Dockerfile -t wzhou88/saigeqtl:0.3.6.1 \
  -t wzhou88/saigeqtl:latest --push .
```

The GitHub Docker action uses the same two platforms. A local build or branch
push does not update the published Docker Hub tags.
