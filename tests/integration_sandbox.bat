#!/usr/bin/env bats
load 'lib/bats-support/load'
load 'lib/bats-assert/load'

LAUNCHER="${BATS_TEST_DIRNAME}/../launch_sandbox.sh"
FIXTURE="${BATS_TEST_DIRNAME}/fixtures/sample_project"

setup() {
    [[ -x "$LAUNCHER" ]] || skip "런처 없음"
    [[ -d "$FIXTURE" ]] || skip "픽스처 없음"
}

@test "샌드박스: 프로젝트 경로 해결 후 pwd" {
    run "$LAUNCHER" --project-path "$FIXTURE" -- pwd
    assert_success; assert_output "/workspace"
}

@test "샌드박스: git 명령 정상 동작" {
    run "$LAUNCHER" --project-path "$FIXTURE" -- git status --porcelain
    assert_success
}

@test "샌드박스: 환경변수 전파 확인" {
    run "$LAUNCHER" --project-path "$FIXTURE" -- sh -c 'echo $PROJECT_PATH'
    assert_success; assert_output "/workspace"
}

@test "샌드박스: 잘못된 경로 시 명확한 에러 + exit 2" {
    run "$LAUNCHER" --project-path "/no/such/path" -- pwd
    assert_failure
    assert_output --partial "프로젝트 경로 없음"
}