FROM ubuntu:20.04

LABEL maintainer="wzhou@broadinstitute.org"

ENV LC_ALL=C.UTF-8
ENV LANG=C.UTF-8
ENV OMP_NUM_THREADS=1
# Force step_2 to use 1 single thread. More threads are ineffective
ENV PIXI_NO_PATH_UPDATE=1

RUN apt-get update -qq && \
    apt-get install -y pigz && \
    apt-get -y install curl time && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY pixi.toml pixi.lock ./

RUN curl -fsSL https://pixi.sh/install.sh | sh && \
    mv /root/.pixi/bin/pixi /bin && pixi install --frozen && \
    rm -rf /root/.cache && \
    pixi run --frozen Rscript -e 'install.packages("lintools", repos="https://cloud.r-project.org")' && \
    pixi run --frozen install-github-deps

COPY . .
RUN pixi run --frozen bash scripts/build_source.sh && \
    pixi run --frozen R CMD INSTALL SAIGEQTL_*.tar.gz && \
    pixi run --frozen Rscript -e 'library(SAIGEQTL); testthat::test_file("tests/testthat/test-genotype-packing.R", stop_on_failure=TRUE)'

# Create Singularity-compatible wrapper scripts
RUN for script in step1_fitNULLGLMM_qtl.R step2_tests_qtl.R step3_gene_pvalue_qtl.R makeGroupFile.R; do \
      echo '#!/bin/bash' > /usr/local/bin/$script && \
      echo 'cd /app' >> /usr/local/bin/$script && \
      echo 'exec pixi run --frozen Rscript /app/extdata/'$script' "$@"' >> /usr/local/bin/$script && \
      chmod +x /usr/local/bin/$script; \
    done && \
    step1_fitNULLGLMM_qtl.R --help && \
    step2_tests_qtl.R --help && \
    step3_gene_pvalue_qtl.R --help && \
    makeGroupFile.R --help

RUN cp -a extdata/input/ /usr/local/bin/

RUN rm -r src/
RUN rm -r R/
