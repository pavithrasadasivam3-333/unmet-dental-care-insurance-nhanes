# Image that builds the report in report.html
FROM rocker/r-ver:4.6.1

RUN apt-get update && apt-get install -y --no-install-recommends \
    pandoc make curl cmake libuv1-dev libicu-dev \
    libcurl4-openssl-dev libssl-dev libxml2-dev zlib1g-dev \
    libcairo2-dev libpng-dev libfontconfig1-dev libfreetype6-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /project

# Install the R packages listed in renv.lock
COPY renv.lock .
COPY .Rprofile .
COPY renv/activate.R renv/
COPY renv/settings.json renv/
RUN Rscript -e "renv::restore(prompt = FALSE)"

# Copy the rest of the project
COPY . .
# Windows line endings (CRLF) break make and R scripts on Linux, so remove them
RUN sed -i 's/\r$//' Makefile report.Rmd code/*.R
RUN mkdir -p data output report

# When the container runs: rebuild everything and put the report in /project/report
CMD ["/bin/sh", "-c", "make clean && make report.html && cp report.html report/"]
