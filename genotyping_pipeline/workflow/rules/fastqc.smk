rule fastqc:
    input:
        get_fastq_for_fastqc
    output:
        html = f"{path}/{{plate}}/fastqc/{{sample}}_{{read}}_001_fastqc.html",
        zip = f"{path}/{{plate}}/fastqc/{{sample}}_{{read}}_001_fastqc.zip"
    wrapper:
        "v7.2.0/bio/fastqc"