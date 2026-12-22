// =============================================================================
// FILE:    vars/notifySlack.groovy
// PURPOSE: Global pipeline variable for the shared library 'company-ci-lib'.
//          Any Jenkinsfile that loads this library can call:
//
//              notifySlack channel: '#releases', status: 'SUCCESS'
//              notifySlack()                        // uses defaults below
//
// WHY `call`? A `vars/<name>.groovy` file becomes a global variable named
//   <name>. Calling it like a function invokes its `call(...)` method.
// DEFAULT COLOR FROM STATUS:
//   SUCCESS -> good (green) | FAILURE -> danger (red) | anything else -> warning
// REQUIRES: Slack Notification plugin on the controller.
// =============================================================================

def call(Map config = [:]) {
    String channel = config.get('channel', '#ci-builds')
    String status  = config.get('status', 'INFO')
    String color   = config.get('color') ?: statusColor(status)

    slackSend(
        channel: channel,
        color  : color,
        message: "${status}: ${env.JOB_NAME} #${env.BUILD_NUMBER} (<${env.BUILD_URL}|Open build>)"
    )
}

// Helper method used by call(). Only the FILE NAME (notifySlack) becomes the
// global variable; methods in this file are reachable as notifySlack.<method>
// but the intended entry point is call().
def statusColor(String status) {
    switch (status) {
        case 'SUCCESS': return 'good'
        case 'FAILURE': return 'danger'
        default:        return 'warning'
    }
}
