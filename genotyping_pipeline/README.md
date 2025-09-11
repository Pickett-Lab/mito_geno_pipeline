# Genotyping Pipeline

This directory contains a Snakemake pipeline for genotyping analysis.

## Directory Structure

- `config/` - Configuration files for the pipeline
- `resources/` - External resources and tools (e.g., VarScan)
- `workflow/` - Main workflow files including Snakefile and rules
  - `envs/` - Conda environment specifications
  - `rules/` - Individual rule files for different analysis steps
  - `scripts/` - Custom scripts used in the pipeline

## Usage

To run the pipeline:

```bash
snakemake 
```

## Pipeline Steps

The pipeline includes the following analysis steps:
- FastQC quality control
- Read mapping with BWA
- Variant calling
- Analysis and filtering

## Requirements

- Snakemake
- FastQC
- SAMtools
- pigz
- BCFtools
- BWA

