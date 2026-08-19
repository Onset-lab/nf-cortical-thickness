#!/usr/bin/env nextflow

nextflow.enable.dsl = 2

include { PIPELINE_INITIALISATION } from './subworkflows/local/pipeline_initialisation/main.nf'
include { CORTICAL_THICKNESS } from './modules/local/cortical_thickness/main.nf'
include { CORTICAL_THICKNESS_STATS } from './modules/local/cortical_thickness_stats/main.nf'

def registerOnComplete() {
    workflow.onComplete = {
        log.info " "
        log.info "Pipeline completed at: $workflow.complete"
        log.info "Execution status: ${ workflow.success ? 'OK' : 'failed' }"
        log.info "Execution duration: $workflow.duration"
    }
}

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    RUN MAIN WORKFLOW
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

workflow {

    main:
    //
    // SUBWORKFLOW: Run initialisation tasks
    //
    if(params.help) {
        usage = file("$baseDir/USAGE")

        bindings = ["output_dir":"$params.output_dir"]

        engine = new groovy.text.SimpleTemplateEngine()
        template = engine.createTemplate(usage.text).make(bindings)

        print template.toString()
        return
    }
    PIPELINE_INITIALISATION (
        params.input,
        params.template_dir,
        params.output_dir
    )

    ch_ct = PIPELINE_INITIALISATION.out.t1
        .combine(PIPELINE_INITIALISATION.out.template)

    CORTICAL_THICKNESS(ch_ct)

    ch_stats = CORTICAL_THICKNESS.out.thickness
        .join(PIPELINE_INITIALISATION.out.atlas)

    CORTICAL_THICKNESS_STATS(ch_stats)

    registerOnComplete()
}
