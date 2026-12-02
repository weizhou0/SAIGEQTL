# SAIGEQTL News

## Version 0.3.6.1 (2026-12-01)

- Initialize the first packed genotype byte for every Step 1 marker. Previously,
  uninitialized bits could change the first four stored dosages, affecting GRM
  construction and variance-ratio estimation. Re-run Step 1 and downstream
  association analyses to regenerate results with corrected genotypes.
- Add BED round-trip regression coverage for GRM and variance-ratio stores,
  missing genotypes, reordered samples, and partial bytes.
- Build and test Docker images for Linux amd64 and arm64 (including Docker on
  Intel and Apple Silicon Macs), retaining the bundled tutorial inputs.
- Resolve dependency headers when installing an unpacked R source archive.


## Version 0.3.5 (2025-12-08)

### Changes
- Updated package structure to follow Bioconductor guidelines
- Updated DESCRIPTION file with proper formatting and metadata
- Improved documentation

## Version 0.3.4

### Changes
- Bug fixes and performance improvements

## Version 0.3.0

### New Features
- Initial public release of SAIGEQTL
- Implements Generalized Poisson mixed model for eQTL mapping
- Support for single-cell expression data
- Efficient handling of large-scale genomics data
- Integration with BGEN and other genotype file formats
