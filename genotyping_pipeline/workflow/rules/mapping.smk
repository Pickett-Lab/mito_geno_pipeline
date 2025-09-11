rule bwa_mem:
    input:
        reads=get_reads_for_sample,
        idx=multiext(f"{ref_seq}", ".amb", ".ann", ".bwt", ".pac", ".sa")
    output:
        f"{path}/{{plate}}/mapped/{{sample}}.bam"
    log:
        f"{path}/{{plate}}/logs/bwa_mem/{{sample}}.log"
    threads: 8
    wrapper:
        "v7.2.0/bio/bwa/mem"

rule samtools_sort:
    input:
        f"{path}/{{plate}}/mapped/{{sample}}.bam",
    output:
        f"{path}/{{plate}}/mapped/{{sample}}.sorted.bam",
    log:
        f"{path}/{{plate}}/logs/samtools_sort/{{sample}}.log",
    params:
        extra="-m 4G",
    threads: 8
    wrapper:
        "v7.2.0/bio/samtools/sort"