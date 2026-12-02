# Step 1 genotype packing regression

CASTIE PR 4 identified an inherited uninitialized byte in
`NullGenoClass::Get_OneSNP_Geno_atBeginning`. `setGenotype` ORs each genotype into
that byte. The byte must start at zero before the first sample, as it already
does after each push. Without initialization, the first four stored dosages can
change even though marker QC used the correctly decoded BED input.

The round-trip test writes a synthetic BED independently in R, then reads it
through the installed package's actual Step 1 storage and decoding functions.
It covers all 81 combinations of the first four dosages, a missing-genotype
marker, sample counts 3/4/5/7/8/9, reordered subsets, and GRM, common
variance-ratio, and categorical variance-ratio stores. There are 21 matrix
comparisons covering 10,086 dosages.

```bash
pixi run --frozen install-standard
pixi run --frozen Rscript -e 'library(SAIGEQTL); testthat::test_file("tests/testthat/test-genotype-packing.R", stop_on_failure=TRUE)'
NOT_CRAN=true pixi run --frozen Rscript -e 'library(SAIGEQTL); testthat::test_dir("tests/testthat", stop_on_failure=TRUE)'
pixi run --frozen bash scripts/build_source.sh
mkdir -p /tmp/saigeqtl-library
pixi run --frozen R CMD INSTALL --library=/tmp/saigeqtl-library SAIGEQTL_0.3.6.1.tar.gz
SAIGEQTL_LIBRARY_PATH=/tmp/saigeqtl-library bash testing/run_regression_test.sh comprehensive
```

A zero-filled stack can hide the original bug. To check sensitivity, compile the
original `GENO_null.cpp` in a separate test build with
`-ftrivial-auto-var-init=pattern` (Clang/GCC versions supporting that option).
The nonzero pattern represents possible preexisting stack contents. This is a
regression-detection experiment, not a measurement of production error rates.
The original function fails all 21 dosage comparisons under this setup; the
initialized function passes.

The example workflow fits a null model and compares PLINK, VCF, and BGEN
association outputs. It is complementary to the exact genotype test: matching
association formats alone cannot detect a corrupt variance ratio shared by all
formats. Re-run Step 1 and downstream analyses to replace results from affected
builds. See `docker/readme.md` for multi-platform container validation.
