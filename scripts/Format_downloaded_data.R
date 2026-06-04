library(GEOquery)
library(data.table)
library(readxl)
library(stringr)

args <- commandArgs(trailingOnly = TRUE)
#work_dir <- args[1]
work_dir <- "data"

# CLIN.txt
gse <- getGEO("GSE123728", GSEMatrix = TRUE) #GSE123728
eset <- gse[[1]]
clin_geo <- pData(eset)
rownames(clin_geo) <- clin_geo$geo_accession
clin_geo <- clin_geo[order(rownames(clin_geo)), ]

# load clinical metadata from https://precog.stanford.edu/
clin_precog <- readRDS(file.path('C:/Insight/data/PRECOG', 'ici_precog_all_datasets_clinical.rds'))
datasetID <-  "GSE123728"

clin_precog <- clin_precog[clin_precog$Dataset == datasetID, ]
clin <- dplyr::left_join(
  clin_precog,
  clin_geo,
  by = "geo_accession"
)

write.table(clin, file=file.path(work_dir, 'CLIN.txt'), sep = "\t" , quote = FALSE , row.names = FALSE)

# EXP_TPM.tsv
expr <- exprs(eset)
dim(expr)

## gene annotation
feat <- fData(eset)
head(feat)

genes <- feat$ORF
rownames(expr) <- genes

write.table(expr, file=file.path(work_dir, 'EXP_TPM.tsv'), sep = "\t" , quote = FALSE , row.names = TRUE, col.names=TRUE)
