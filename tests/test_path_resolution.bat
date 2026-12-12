#!/usr/bin/env bats
load 'lib/bats-support/load'
load 'lib/bats-assert/load'

setup() {
    source "${BATS_TEST_DIRNAME}/../lib/path_resolver.sh"
    export TEST_TMPDIR="$(mktemp -d)"
}
teardown() { rm -rf "$TEST_TMPDIR"; }

@test "명시적 유효 경로 해결" {
    mkdir -p "$TEST_TMPDIR/project"
    run resolve_project_path "$TEST_TMPDIR/project"
    assert_success; assert_output "$TEST_TMPDIR/project"
}

@test "존재하지 않는 경로 실패" {
    run resolve_project_path "$TEST_TMPDIR/none"
    assert_failure
}

@test "환경변수 폴백 우선순위" {
    mkdir -p "$TEST_TMPDIR/from_env"
    export MY_VAR="$TEST_TMPDIR/from_env"
    run resolve_project_path "" "MY_VAR"
    assert_success; assert_output "$TEST_TMPDIR/from_env"
}

@test "우선순위: 명시적 > 환경변수 > 기본값" {
    mkdir -p "$TEST_TMPDIR/explicit" "$TEST_TMPDIR/env"
    export FALLBACK="$TEST_TMPDIR/env"
    run resolve_project_path "$TEST_TMPDIR/explicit" "FALLBACK"
    assert_success; assert_output "$TEST_TMPDIR/explicit"
}

@test "심볼릭 링크 정규화" {
    mkdir -p "$TEST_TMPDIR/real"
    ln -s "$TEST_TMPDIR/real" "$TEST_TMPDIR/link"
    run resolve_project_path "$TEST_TMPDIR/link"
    assert_success; assert_output "$TEST_TMPDIR/real"
}