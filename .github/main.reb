Rebol [
	purpose: "Specification for the Rebol-Easing CI workflow"
]

name: "Rebol-Easing CI"
nest: %Rebol-Easing.nest
on: [
	push pull_request [branches: [main]]
]
jobs: [
	windows [arch: [x64 x86 arm64]]
	linux   [arch: [x64 x86]]
	macos   [arch: [x64 arm64] if-rule: manual]
]
steps: [
	install "32bit gcc" [gcc-multilib g++-multilib] only linux
	build  "Rebol/Easing extension @ARCH@" %easing-@ARCH@.rebx %easing-@OS@-@ARCH@.rebx
	test   %ci-test.r3 skip [windows-arm64 linux-x86]
	upload %*.rebx*
]
