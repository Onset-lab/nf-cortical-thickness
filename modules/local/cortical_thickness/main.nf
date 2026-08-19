
process CORTICAL_THICKNESS {
    tag "$meta.id"

    container "scilus/scilus:2.0.2"

    input:
    tuple val(meta), path(t1), path(brain_template), path(brain_probability_mask), path(priors), path(registration_mask), path(brain_template_cerebellum)

    output:
    tuple val(meta), path("*__thickness.nii.gz")        , emit: thickness
    tuple val(meta), path("*__segmentation.nii.gz")     , emit: segmentation
    tuple val(meta), path("*__brain_mask.nii.gz")       , emit: brain_mask
    tuple val(meta), path("*__brain_extracted.nii.gz")  , emit: brain_extracted
    tuple val(meta), path("*__posteriors*.nii.gz")      , emit: posteriors
    tuple val(meta), path("*__SubjectToTemplate0GenericAffine.mat"), path("*__SubjectToTemplate1Warp.nii.gz"), emit: warp
    path "versions.yml"                                 , emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def bspline_smoothing = task.ext.bspline_smoothing ? 1 : 0
    def keep_tmp = task.ext.keep_tmp ? 1 : 0
    def registration_mask_arg = "$registration_mask" ? "-f $registration_mask" : ""

    if ( task.ext.threads ) args += " -n " + task.ext.threads

    """
    export ITK_GLOBAL_DEFAULT_NUMBER_OF_THREADS=$task.cpus
    export OMP_NUM_THREADS=1
    export OPENBLAS_NUM_THREADS=1
    export ANTS_RANDOM_SEED=1234

    antsCorticalThickness.sh -d 3 \
        -a $t1 \
        -e $brain_template \
        -m $brain_probability_mask \
        -p priors%d.nii.gz \
        $registration_mask_arg \
        -b $bspline_smoothing \
        -k $keep_tmp \
        -t $brain_template_cerebellum \
        $args \
        -o ${prefix}__

    mv ${prefix}__CorticalThickness.nii.gz ${prefix}__thickness.nii.gz
    mv ${prefix}__BrainSegmentation.nii.gz ${prefix}__segmentation.nii.gz
    mv ${prefix}__BrainExtractionMask.nii.gz ${prefix}__brain_mask.nii.gz
    mv ${prefix}__ExtractedBrain0N4.nii.gz ${prefix}__brain_extracted.nii.gz
    for f in ${prefix}__BrainSegmentationPosteriors*.nii.gz; do
        mv "\$f" "\${f/BrainSegmentationPosteriors/posteriors}"
    done

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        ants: 2.5.3
    END_VERSIONS
    """

    stub:
    def prefix = task.ext.prefix ?: "${meta.id}"

    """
    antsCorticalThickness.sh -h

    touch ${prefix}__thickness.nii.gz
    touch ${prefix}__segmentation.nii.gz
    touch ${prefix}__brain_mask.nii.gz
    touch ${prefix}__brain_extracted.nii.gz
    touch ${prefix}__posteriors1.nii.gz
    touch ${prefix}__SubjectToTemplate0GenericAffine.mat
    touch ${prefix}__SubjectToTemplate1Warp.nii.gz
    touch ${prefix}__TemplateToSubject1GenericAffine.mat
    touch ${prefix}__TemplateToSubject0Warp.nii.gz

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        ants: 2.5.3
    END_VERSIONS
    """
}
