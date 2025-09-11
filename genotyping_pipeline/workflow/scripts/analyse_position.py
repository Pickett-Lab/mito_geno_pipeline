import pandas as pd
import matplotlib.pyplot as plt
import numpy as np
import sys

# Set up logging like in the R example
sys.stderr = open(snakemake.log[0], 'w')
sys.stdout = open(snakemake.log[0], 'a')

# Access Snakemake inputs/outputs/params
vcf_file = snakemake.input.vcf
output_csv = snakemake.output.csv  
output_plot = snakemake.output.plot
position = snakemake.params.position

print(f"Analyzing position {position} in VCF file: {vcf_file}")

# Read VCF file
data = []
samples = []

with open(vcf_file, 'r') as f:
    for line in f:
        if line.startswith('#CHROM'):
            # Get sample names from header
            samples = line.strip().split('\t')[9:]
        elif not line.startswith('#'):
            fields = line.strip().split('\t')
            pos = int(fields[1])
            
            # Look for specified position
            if pos == position:
                # Extract FORMAT fields
                format_fields = fields[8].split(':')
                
                for i, sample in enumerate(samples):
                    sample_data = fields[9 + i].split(':')
                    sample_dict = {'sample': sample, 'position': pos}
                    
                    # Map format fields to values
                    for j, field in enumerate(format_fields):
                        if j < len(sample_data):
                            value = sample_data[j]
                            if field == 'FREQ':
                                # Convert frequency to numeric
                                value = float(value.replace('%', '')) if value not in ['.', ''] else np.nan
                            elif field in ['DP', 'RD', 'AD', 'GQ']:
                                # Convert numeric fields
                                value = int(value) if value not in ['.', ''] else np.nan
                            sample_dict[field] = value
                    
                    data.append(sample_dict)
                break

# Create DataFrame
if data:
    df = pd.DataFrame(data)
    df = df.dropna(subset=['FREQ', 'DP'])  # Remove samples with missing key data
    
    print(f"Found {len(df)} samples with data for position {position}")
    
    # Save to CSV
    df.to_csv(output_csv, index=False)
    
    # Create plot
    plt.figure(figsize=(10, 6))
    plt.scatter(df['DP'], df['FREQ'], alpha=0.6)
    plt.xlabel('Read Depth (DP)')
    plt.ylabel('Variant Frequency (%)')
    plt.title(f'Position {position}: Depth vs Heteroplasmy')
    
    # Add trend line if enough data points
    if len(df) > 2:
        z = np.polyfit(df['DP'], df['FREQ'], 1)
        p = np.poly1d(z)
        plt.plot(df['DP'], p(df['DP']), "r--", alpha=0.8)
    
    plt.tight_layout()
    plt.savefig(output_plot, dpi=300, bbox_inches='tight')
    plt.close()
    
    # Log summary statistics
    print(f"Position {position} Analysis Summary")
    print(f"Total samples: {len(df)}")
    print(f"Mean depth: {df['DP'].mean():.2f}")
    print(f"Mean heteroplasmy: {df['FREQ'].mean():.2f}%")
    print(f"Samples >50% heteroplasmy: {len(df[df['FREQ'] > 50])}")
    
else:
    # Position not found
    print(f"Position {position} not found in VCF file")
    pd.DataFrame({'message': [f'Position {position} not found in VCF']}).to_csv(output_csv, index=False)
    plt.figure()
    plt.text(0.5, 0.5, f'Position {position} not found', ha='center', va='center')
    plt.savefig(output_plot)
    plt.close()

print("Analysis completed successfully")