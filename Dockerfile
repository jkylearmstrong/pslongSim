# Multi-stage build: restore the packages in renv.lock, then copy them into a clean runtime image.
# Keep this R version in step with the one recorded in renv.lock.

FROM rocker/r-ver:4.5.2 AS builder

WORKDIR /build

# Install compile-time system dependencies (needed when a package has no binary)
RUN apt-get update && apt-get install -y --no-install-recommends \
    libxml2-dev \
    libssl-dev \
    libcurl4-openssl-dev \
    gfortran \
    libgsl-dev \
    libglpk-dev \
    && rm -rf /var/lib/apt/lists/*

# Dated Posit snapshot with prebuilt Ubuntu 24.04 packages. renv uses it in place of the CRAN mirrors in renv.lock.
# With the renv cache off, packages are installed into the library itself rather than symlinked from a cache that
# the runtime stage doesn't copy.
ENV RENV_CONFIG_REPOS_OVERRIDE=https://packagemanager.posit.co/cran/__linux__/noble/2026-03-10 \
    RENV_CONFIG_CACHE_ENABLED=FALSE

# Restore the exact versions in renv.lock. Only the lockfile is copied first, so this layer is rebuilt only when it
# changes.
COPY renv.lock .
RUN Rscript -e "install.packages('renv', repos = Sys.getenv('RENV_CONFIG_REPOS_OVERRIDE'))" \
    && Rscript -e "renv::restore(library = .libPaths()[1], prompt = FALSE)"

# Copy complete source code
COPY . .

# Install local package
RUN R CMD INSTALL --no-test-load .

# Runtime stage: minimal footprint without build tools
FROM rocker/r-ver:4.5.2

WORKDIR /workspace

# Install only runtime libraries (no dev tools). The upgrade brings in Ubuntu security fixes released since the
# base image was built.
RUN apt-get update && apt-get upgrade -y && apt-get install -y --no-install-recommends \
    libxml2 \
    libssl3 \
    libcurl4 \
    libgsl27 \
    libglpk40 \
    && rm -rf /var/lib/apt/lists/*

# Use the packages installed in the image, even if the mounted project has activated renv
ENV RENV_CONFIG_AUTOLOADER_ENABLED=FALSE

# Copy installed packages from builder
COPY --from=builder /usr/local/lib/R/site-library /usr/local/lib/R/site-library

# Copy package source and data
COPY --from=builder /build /workspace

# Default: interactive R session. Not --vanilla, which would skip the image's package repository settings.
CMD ["R", "--no-save"]
