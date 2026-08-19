
def logoHeader(){
    // Log colors ANSI codes
    def c_reset = "\033[0m";
    def c_dim = "\033[2m";
    def c_blue = "\033[0;34m";

    return """
    ${c_dim}-----------------------------------${c_reset}
    ${c_blue}    ___  _   _ ____  _____ _____   ${c_reset}
    ${c_blue}   / _ \\| \\ | / ___|| ____|_   _|  ${c_reset}
    ${c_blue}  | | | |  \\| \\___ \\|  _|   | |    ${c_reset}
    ${c_blue}  | |_| | |\\  |___) | |___  | |    ${c_reset}
    ${c_blue}   \\___/|_| \\_|____/|_____| |_|    ${c_reset}

    ${c_dim}------------------------------------${c_reset}
    """.stripIndent()
}

workflow PIPELINE_INITIALISATION {

    take:
    input           // path
    template_dir    // path
    outdir          // path

    main:

    log.info logoHeader()
    log.info "\033[0;33m ${workflow.manifest.name} \033[0m"
    log.info "  ${workflow.manifest.description}"
    log.info "  Version: ${workflow.manifest.version}"
    log.info "  Github: ${workflow.manifest.homePage}"
    log.info " "

    if (input) {
        t1_channel = Channel.fromPath("$input/**/*t1.nii.gz")
                        .map{ch1 ->
                            def fmeta = [:]
                            // Set meta.id
                            fmeta.id = ch1.parent.name
                            [fmeta, ch1]
                            }
        atlas_channel = Channel.fromPath("$input/**/*atlas.nii.gz")
                        .map{ch1 ->
                            def fmeta = [:]
                            // Set meta.id
                            fmeta.id = ch1.parent.name
                            [fmeta, ch1]
                            }
    }
    else {
        log.error "Please provide --input."
        exit 1
    }

    if (template_dir) {
        template = Channel.fromPath("$template_dir/T_template0.nii.gz")
        template_stripped = Channel.fromPath("$template_dir/T_template0_BrainCerebellum.nii.gz")
        probability_mask = Channel.fromPath("$template_dir/T_template0_BrainCerebellumProbabilityMask.nii.gz")
        registration_mask = Channel.fromPath("$template_dir/T_template0_BrainCerebellumRegistrationMask.nii.gz")
        priors = Channel.fromPath("$template_dir/Priors/priors{1,2,3,4,5,6}.nii.gz")
                    .toSortedList{ p -> p.name }
                    .map{ it -> [it] }

        template_channel = template
                                .combine(probability_mask)
                                .combine(priors)
                                .combine(registration_mask)
                                .combine(template_stripped)
    }
    else {
        log.error "Please provide --template_dir."
        exit 1
    }
    log.info "\033[0;33m Parameters \033[0m"
    log.info " Input: ${input}"

    log.info " Template directory: ${template_dir}"
    log.info " Output directory: ${outdir}"

    emit:
    t1 = t1_channel                 // channel: [ val(meta), [ t1 ] ]
    template = template_channel     // channel: [ template, probability_mask, priors, registration_mask, template_stripped ]
    atlas = atlas_channel           // channel: [ val(meta), [ atlas ] ]
}
