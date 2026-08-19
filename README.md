# nf-cortical-thickness

Compute cortical thickness from T1-weighted MRI images using ANTs (`antsCorticalThickness.sh` / `KellyKapowski`) and report mean thickness per label of a subject-space atlas.

## Citation

If you use this pipeline, please cite the following works:

- **ANTs**:  
    Avants, Brian B., et al. "Advanced normalization tools (ANTS)." *Insight j* 2.365 (2009): 1-35.  
    [https://doi.org/10.54294/uvnhin](https://doi.org/10.54294/uvnhin)

- **Cortical thickness (DiReCT / KellyKapowski)**:  
    Das, Sandhitsu R., et al. "Registration based cortical thickness measurement." *NeuroImage* 45.3 (2009): 867-879.  
    [https://doi.org/10.1016/j.neuroimage.2008.12.016](https://doi.org/10.1016/j.neuroimage.2008.12.016)

- **Singularity**:  
    Kurtzer GM, Sochat V, Bauer MW. "Singularity: Scientific containers for mobility of compute." *PLoS ONE* 12(5): e0177459 (2017).  
    [https://doi.org/10.1371/journal.pone.0177459](https://doi.org/10.1371/journal.pone.0177459)

- **Nextflow**:  
    P. Di Tommaso, et al. "Nextflow enables reproducible computational workflows." *Nature Biotechnology* 35, 316–319 (2017).  
    [https://doi.org/10.1038/nbt.3820](https://doi.org/10.1038/nbt.3820)

## Containerized Execution

### Docker
To run with Docker, use the Docker profile:  
`-profile docker`

### Singularity
To run with Singularity, use the Singularity profile:  
`-profile singularity`

### Apptainer
To run with Apptainer, use the Apptainer profile:  
`-profile apptainer`

## Template

The `--template_dir` folder (ANTs OASIS-style template, priors, and masks) can be downloaded here:  
[https://drive.google.com/file/d/1HLOmSl-2G5OUufxu82OJxb9GBQo62wNp/view?usp=sharing](https://drive.google.com/file/d/1HLOmSl-2G5OUufxu82OJxb9GBQo62wNp/view?usp=sharing)

## Usage

Refer to the **USAGE** section or run the following command for detailed help:  
`nextflow run main.nf --help`
