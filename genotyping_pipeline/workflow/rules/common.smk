import glob
import pandas as pd
from snakemake.utils import validate

# Validate config (you'll need to create a schema later)
# validate(config, schema="../schemas/config.schema.yaml")

# Configuration
path = config["paths"]["input"]
ref_seq = config["ref"]["sequence"]
varscan = config["tools"]["varscan"]
extension = config["samples"]["extension"]

# Auto-detect samples using glob_wildcards
PLATES_RAW, SAMPLES_RAW, READS_RAW, EXTENSION_RAW = glob_wildcards(f"{path}/{{plate}}/fastq/{{sample}}_{{read}}_001.{{extension}}")

# Filter out any samples containing "Undetermined"
def filter_samples():
    plates = []
    samples = []
    reads = []
    extensions = []
    
    for i, sample in enumerate(SAMPLES_RAW):
        if "Undetermined" not in sample:
            plates.append(PLATES_RAW[i])
            samples.append(SAMPLES_RAW[i])
            reads.append(READS_RAW[i])
            extensions.append(EXTENSION_RAW[i])
    
    return list(set(plates)), list(set(samples)), reads, extensions

PLATES, SAMPLES, READS, EXTENSION = filter_samples()

# Wildcard constraints
wildcard_constraints:
    plate="|".join(PLATES),
    sample="|".join(SAMPLES),

## Helpter functions 
def get_reads_for_sample(wildcards):
    """Get the read files for a specific sample"""
    return expand(f"{path}/{wildcards.plate}/fastq/{wildcards.sample}_{{read}}_001.{{extension}}",
                  read=config["samples"]["reads"], extension=config["samples"]["extension"])
def get_fastq_for_fastqc(wildcards):
    """Get a single fastq file for FastQC analysis"""
    return f"{path}/{wildcards.plate}/fastq/{wildcards.sample}_{wildcards.read}_001.{config['samples']['extension']}"

def get_vcfs_for_plate(wildcards):
    """Get all VCF files for a specific plate"""
    return expand(f"{path}/{wildcards.plate}/vcf/{{sample}}.vcf.gz", sample=SAMPLES)


def get_final_output():
    """Define the final outputs of the pipeline"""
    final_output = []
    
    # Add the main analysis output for each plate (this is what your current rule all targets)
    final_output.extend(
        expand(f"{path}/{{plate}}/output/position_analysis.csv", plate=PLATES)
    )
    # Add FastQC outputs
    final_output.extend(
        expand(f"{path}/{{plate}}/fastqc/{{sample}}_{{read}}_001_fastqc.html",
               plate=PLATES, sample=SAMPLES, read=config["samples"]["reads"])
    )
    
    return final_output