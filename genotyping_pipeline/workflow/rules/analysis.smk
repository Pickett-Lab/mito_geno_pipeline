rule analyze_position:
    input:
        vcf = f"{path}/{{plate}}/output/merged.vcf"
    output:
        csv = f"{path}/{{plate}}/output/position_analysis.csv",
        plot = f"{path}/{{plate}}/output/heteroplasmy_plot.png"
    log:
        f"{path}/{{plate}}/logs/analysis/position_analysis_{{plate}}.log"
    params:
        position = config["params"]["analysis"]["position"]
    script:
        "../scripts/analyse_position.py"