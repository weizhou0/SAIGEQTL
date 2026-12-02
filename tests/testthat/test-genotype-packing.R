# A BED round trip through the actual Step 1 genotype stores. Exercise all
# 3^4 dosage combinations in the first byte, and full/partial trailing bytes.
write_packing_fixture <- function(prefix) {
    first <- as.matrix(expand.grid(rep(list(0:2), 4)))
    geno <- rbind(t(first), matrix(rep(c(0L, 1L, 2L, 1L), 2L), 8L, nrow(first)))
    storage.mode(geno) <- "integer"
    geno <- cbind(geno, c(NA, 2L, 1L, 0L, NA, 2L, 1L, 0L, 2L, 1L, 0L, 1L))
    write.table(cbind(0, paste0("sample", seq_len(nrow(geno))), 0, 0, 0, -9),
                paste0(prefix, ".fam"), quote = FALSE, row.names = FALSE, col.names = FALSE)
    write.table(cbind(1, paste0("marker", seq_len(ncol(geno))), 0,
                      seq_len(ncol(geno)), "A", "C"), paste0(prefix, ".bim"),
                quote = FALSE, row.names = FALSE, col.names = FALSE)
    bytes <- as.raw(c(0x6c, 0x1b, 0x01))
    for (j in seq_len(ncol(geno))) {
        dosage <- geno[, j]
        code <- c(3L, 2L, 0L)[dosage + 1L]
        code[is.na(dosage)] <- 1L
        for (i in seq(1L, length(code), by = 4L)) {
            bytes <- c(bytes, as.raw(sum(code[i:(i + 3L)] * 4L^(0:3))))
        }
    }
    writeBin(bytes, paste0(prefix, ".bed"))
    geno
}

test_that("Step 1 stores preserve BED dosages in every packed byte", {
    prefix <- tempfile("packing-")
    on.exit(unlink(paste0(prefix, c(".bed", ".bim", ".fam"))), add = TRUE)
    geno <- write_packing_fixture(prefix)
    for (samples in list(1:3, 1:4, 1:5, 1:7, 1:8, 1:9, c(12L, 3L, 1L, 9L, 2L))) {
        expected <- geno[samples, , drop = FALSE]
        for (j in seq_len(ncol(expected))) {
            missing <- is.na(expected[, j])
            # C++ round() rounds a positive half away from zero.
            expected[missing, j] <- floor(mean(expected[, j], na.rm = TRUE) + 0.5)
        }
        for (mode in c("grm", "variance-ratio", "categorical")) {
            SAIGEQTL:::setgenoNULL()
            SAIGEQTL:::setminMAFforGRM(0)
            SAIGEQTL:::setmaxMissingRateforGRM(1)
            SAIGEQTL:::setminMAC_VarianceRatio(0, if (mode == "categorical") 100 else -1,
                                              mode != "grm")
            set.seed(42)
            SAIGEQTL:::setgeno(paste0(prefix, ".bed"), paste0(prefix, ".bim"),
                              paste0(prefix, ".fam"), as.integer(samples),
                              seq_len(nrow(geno)) %in% samples, 1, FALSE)
            if (mode == "grm") {
                indices <- seq_len(ncol(geno)) - 1L
                read_marker <- SAIGEQTL:::Get_OneSNP_Geno
            } else {
                indices <- as.integer(SAIGEQTL:::getIndexVec_forVarRatio())
                read_marker <- SAIGEQTL:::Get_OneSNP_Geno_forVarRatio
            }
            expect_gt(length(indices), 0L)
            actual <- vapply(seq_along(indices) - 1L,
                             function(i) as.integer(read_marker(i)), integer(length(samples)))
            expect_equal(unname(actual), unname(expected[, indices + 1L, drop = FALSE]),
                         info = paste(mode, "samples", paste(samples, collapse = ",")))
        }
    }
})
