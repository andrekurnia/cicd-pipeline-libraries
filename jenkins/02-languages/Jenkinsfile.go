// =============================================================================
// FILE:    Jenkinsfile.go
// PURPOSE: CI pipeline for a Go module: vet -> test with coverage -> build
//          a static binary -> archive it.
// STAGES:  Vet -> Test -> Build
// PLUGINS: Pipeline Aggregate, Docker Pipeline, Workspace Cleanup.
// BEFORE YOU RUN:
//   - Adjust the image tag (golang:1.22) to your go.mod version.
//   - Change ./cmd/app to your main package path.
//   - If you want JUnit output in Jenkins, `go test` does not emit JUnit XML.
//     Use `gotestsum --junitfile reports/junit.xml -- ./...`
//     (install it first: go install gotest.tools/gotestsum@latest).
// =============================================================================

pipeline {
    agent {
        docker {
            image 'golang:1.22'
        }
    }

    options {
        timeout(time: 20, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '15'))
        timestamps()
    }

    environment {
        CGO_ENABLED = '0'             // static binary, portable across agents
        GOFLAGS     = '-mod=readonly' // fail if go.mod/go.sum need updates
    }

    stages {
        stage('Vet') {
            steps {
                sh 'go vet ./...'
            }
        }

        stage('Test') {
            steps {
                // No -race flag here: CGO_ENABLED=0 is set below and the race
                // detector requires cgo.
                sh 'go test -v -coverprofile=coverage.out ./...'
                // Print a per-function coverage summary to the build log.
                sh 'go tool cover -func=coverage.out'
            }
        }

        stage('Build') {
            steps {
                sh '''
                    mkdir -p bin
                    go build -trimpath -ldflags="-s -w" -o bin/app ./cmd/app
                '''
                archiveArtifacts artifacts: 'bin/app', fingerprint: true
            }
        }
    }

    post {
        failure { echo 'Go pipeline failed - see console output.' }
        always  { cleanWs() }
    }
}
