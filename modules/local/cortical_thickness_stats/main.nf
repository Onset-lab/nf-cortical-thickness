
process CORTICAL_THICKNESS_STATS {
    tag "$meta.id"

    container "scilus/scilus:2.0.2"

    input:
    tuple val(meta), path(thickness), path(atlas)

    output:
    tuple val(meta), path("*__thickness_stats.csv"), emit: stats
    path "versions.yml"                             , emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def prefix = task.ext.prefix ?: "${meta.id}"

    """
    export ITK_GLOBAL_DEFAULT_NUMBER_OF_THREADS=1
    export OMP_NUM_THREADS=1
    export OPENBLAS_NUM_THREADS=1

    check_affine.py $thickness $atlas

    CopyImageHeaderInformation $thickness $atlas $atlas 1 1 1

    ImageIntensityStatistics 3 $thickness $atlas > raw_stats.txt

    awk '{for(i=1;i<=NF;i++) printf "%s%s", \$i, (i<NF?",":"\\n")}' raw_stats.txt > ${prefix}__thickness_stats.csv

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        ants: 2.5.3
    END_VERSIONS
    """

    stub:
    def prefix = task.ext.prefix ?: "${meta.id}"

    """
    ImageIntensityStatistics

    echo "Label,Mean,Sigma,Skewness,Kurtosis,Entropy,Sum,5th%,95th%,Min,Max" > ${prefix}__thickness_stats.csv

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        ants: 2.5.3
    END_VERSIONS
    """
}
