report.html: report.Rmd output/table1.rds output/figure1.png output/figure1_data.rds
	Rscript -e "rmarkdown::render('report.Rmd')"

output/table1.rds: code/02_make_table1.R data/nhanes_clean.rds
	Rscript code/02_make_table1.R

output/figure1.png output/figure1_data.rds: code/03_make_figure.R data/nhanes_clean.rds
	Rscript code/03_make_figure.R

data/nhanes_clean.rds: code/01_clean_data.R data/DEMO_I.XPT data/HIQ_I.XPT data/OHQ_I.XPT
	Rscript code/01_clean_data.R

data/DEMO_I.XPT data/HIQ_I.XPT data/OHQ_I.XPT:
	Rscript code/00_download_data.R

.PHONY: install clean docker-report docker-report-windows
install:
	Rscript -e "renv::restore(prompt = FALSE)"

clean:
	rm -f output/table1.rds output/figure1.png output/figure1_data.rds data/nhanes_clean.rds report.html

# Runs the image from DockerHub and saves the report in the local folder "report"
# Mac and Linux:
docker-report:
	mkdir -p report
	docker run --rm --platform linux/amd64 -v "$$(pwd)/report":/project/report pavithras33/unmet-dental-care-insurance-nhanes

# Windows (Git Bash)
docker-report-windows:
	mkdir -p report
	docker run --rm -v "/$$(pwd)/report":"//project/report" pavithras33/unmet-dental-care-insurance-nhanes
