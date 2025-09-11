rule mpilup:
    input:
        bam=f"{path}/{{plate}}/mapped/{{sample}}.sorted.bam",
        reference_genome=f"{ref_seq}",
    output:
        f"{path}/{{plate}}/mpileup/{{sample}}.mpileup"
    log:
        f"{path}/{{plate}}/logs/samtools/mpileup/{{sample}}.log",
    shell:
        """
        samtools mpileup -f {input.reference_genome} {input.bam} > {output} 2> {log}
        """

rule varscan:
    input:
        mpileup=f"{path}/{{plate}}/mpileup/{{sample}}.mpileup",
    output:
        f"{path}/{{plate}}/vcf/{{sample}}.vcf"
    log:
        f"{path}/{{plate}}/logs/varscan/{{sample}}.log"
    threads: 4
    shell:
        """
        if [ -s {input.mpileup} ]; then
            java -jar {config[tools][varscan]} mpileup2cns {input.mpileup} --output-vcf 1 \
            --min-coverage {config[params][varscan][min_coverage]} \
            --min-reads2 {config[params][varscan][min_reads2]} \
            --min-avg-qual {config[params][varscan][min_avg_qual]} \
            --min-var-freq {config[params][varscan][min_var_freq]} > {output}.tmp 2> {log}
            awk 'BEGIN{{FS=OFS="\\t"}} /^#CHROM/ {{$NF="{wildcards.sample}"}} {{print}}' {output}.tmp > {output}
            rm {output}.tmp
        else
            echo 'Empty mpileup file, creating empty VCF with header only' >> {log}
            echo '##fileformat=VCFv4.1' > {output}
            echo '##source=VarScan2' >> {output}
            echo -e '#CHROM\\tPOS\\tID\\tREF\\tALT\\tQUAL\\tFILTER\\tINFO\\tFORMAT\\t{wildcards.sample}' >> {output}
        fi
        """

rule compress_vcf:
    input:
        f"{path}/{{plate}}/vcf/{{sample}}.vcf"
    output:
        vcf_gz = f"{path}/{{plate}}/vcf/{{sample}}.vcf.gz",
        index = f"{path}/{{plate}}/vcf/{{sample}}.vcf.gz.tbi"
    shell:
        """
        bgzip -c {input} > {output.vcf_gz}
        tabix -p vcf {output.vcf_gz}
        """

rule merge_vcfs:
    input:
        calls = get_vcfs_for_plate
    output:
        f"{path}/{{plate}}/output/merged.vcf"
    log:
        f"{path}/{{plate}}/logs/bcftools/merge_{{plate}}.log"
    threads: 4
    shell:
        """
        bcftools merge {input.calls} --force-samples -o {output} 2> {log}
        """