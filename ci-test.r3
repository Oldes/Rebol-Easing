Rebol [
	Title:   "Rebol/Easing extension CI test"
	Needs:   3.22.5
	Purpose: {
		Exercises the extension's whole command surface plus the `tween`
		mezzanine. Every curve is checked at its endpoints, at known exact
		values, and - for the monotonic ones - swept across the unit range,
		because a wrong entry in the generated dispatch table is otherwise
		silent: the call still succeeds, it just runs the wrong curve.

		Usage:
			r3 ci-test.r3            ;; full run
			r3 ci-test.r3 --quick    ;; skips the sampled sweep

		Exits with 1 if any assertion failed, so it can gate CI.
	}
]

print ["Running test on Rebol build:" mold to-block system/build]
system/options/quiet: false
system/options/log/rebol: 4

;; Make sure that we load a fresh extension.
;; NOTE: this matters more here than it does for the other extensions - a
;; Rebol/Bulk host already carries a built-in `easing` module, and without
;; this line `import` silently hands back THAT one and the freshly built
;; library is never even opened.
try [system/modules/easing: none]
try [unset in lib 'tween]
try [unset 'tween]


if CI?: any [
	"true" = get-env "CI"
	"true" = get-env "GITHUB_ACTIONS"
	"true" = get-env "TRAVIS"
	"true" = get-env "CIRCLECI"
	"true" = get-env "GITLAB_CI"
][
	;; configure modules location for the CI test
	system/options/modules: dirize to-rebol-file any [
		get-env 'REBOL_MODULES_DIR
		what-dir
	]
]

;; Outside CI the default module directory may still hold a previously
;; INSTALLED easing extension, which would be imported instead of the one
;; just built. Honour an explicit directory here too, so a local run can be
;; pointed at the build output without pretending to be a CI runner.
if all [not CI?  modules-dir: get-env 'REBOL_MODULES_DIR][
	system/options/modules: dirize to-rebol-file modules-dir
]

;; import the extension
easing: import 'easing

print as-yellow "Content of the module..."
? easing

;;=============================================================================
;; Minimal self-contained harness
;;=============================================================================

test-count: 0
fail-count: 0
skip-count: 0
failed: copy []

group: func ["Starts a named group of tests" name [string!]][
	print ajoin [lf as-yellow "== " as-yellow name]
]

;; NOTE: plain `func` with explicit locals - `function` would collect the
;; counter set-words as locals and the totals would never move.
;;
;; A test block must EVALUATE to true; anything else counts as a failure and
;; is printed as the detail, so a check can hand back a string saying what
;; went wrong. Never use `return` inside one - it would return from
;; `--test--` itself and the result would never be counted.
--test--: func [
	"Passes when the code block evaluates to true"
	name [string!]
	code [block!]
	/local result
][
	test-count: test-count + 1
	result: try code
	case [
		error? :result [
			fail-count: fail-count + 1
			append failed name
			print [as-red "[FAIL]" name]
			print [as-red "      " mold/flat :result]
		]
		:result = true [
			print [as-green "[ ok ]" name]
		]
		true [
			fail-count: fail-count + 1
			append failed name
			print [as-red "[FAIL]" name "=>" mold/flat/part :result 60]
		]
	]
	:result
]

--skip--: func ["Counts a test which cannot run here" name [string!]][
	skip-count: skip-count + 1
	print [as-purple "[skip]" name]
]

--rejects--: func [
	"Checks that the code is refused with an error"
	label [string!]
	code  [block!]
][
	--test-- ajoin [label " is refused"] compose/only [error? try (code)]
]

about?: func ["Compares two numbers with a tolerance" a b tol][tol >= abs a - b]

summary: does [
	print ajoin [lf as-yellow "-----------------------------------------------------------------------------"]
	print [
		"tests:" test-count
		as-green ajoin ["passed: " test-count - fail-count - skip-count]
		either fail-count > 0 [as-red ajoin ["failed: " fail-count]][ajoin ["failed: " fail-count]]
		as-purple ajoin ["skipped: " skip-count]
	]
	if fail-count > 0 [
		print as-red ajoin ["^/Failed tests:^/  " mold/flat failed]
	]
	print ""
	quit/return either fail-count > 0 [1][0]
]

;;=============================================================================
;; Options
;;=============================================================================

args: system/options/args
quick?: did find args "--quick" ;; skip the sampled sweep

;; Every command the extension declares, in the order of the generated
;; dispatch table. A missing or misplaced entry here is exactly the class of
;; bug this suite exists to catch.
all-commands: [
	linear
	in-quad     in-cubic     in-quart     in-quint     in-sine     in-circ     in-expo     in-elastic     in-back     in-bounce
	out-quad    out-cubic    out-quart    out-quint    out-sine    out-circ    out-expo    out-elastic    out-back    out-bounce
	in-out-quad in-out-cubic in-out-quart in-out-quint in-out-sine in-out-circ in-out-expo in-out-elastic in-out-back in-out-bounce
]

;; The curves which rise steadily from 0 to 1 without ever leaving the unit
;; range. Back and elastic overshoot on purpose, and bounce is not monotonic
;; between its endpoints, so all three families are handled separately below.
monotonic-commands: [
	linear
	in-quad     in-cubic     in-quart     in-quint     in-sine     in-circ     in-expo
	out-quad    out-cubic    out-quart    out-quint    out-sine    out-circ    out-expo
	in-out-quad in-out-cubic in-out-quart in-out-quint in-out-sine in-out-circ in-out-expo
]

;;=============================================================================
group "Module surface"
;;=============================================================================

--test-- "module imported" [module? easing]

;; A Rebol/Bulk host ships a built-in `easing` module and the user's module
;; directory may hold a previously installed copy - either would import
;; cleanly and quietly make every test below meaningless. `in-out-quint` was
;; added during the conversion, so its absence identifies an older library.
--test-- "the imported module is the freshly built one" [
	either command? attempt [get in easing 'in-out-quint] [true][
		reform ["stale extension loaded from" mold select easing 'lib-file]
	]
]

--test-- "31 commands declared" [31 = length? all-commands]

foreach name all-commands [
	--test-- ajoin ["command " name] compose [command? get in easing (to lit-word! name)]
]

;; The generator injects the `_init` command, which calls Easing_Init() when
;; the module body evaluates, and hides it afterwards.
--test-- "the generated _init command is hidden" [none? in easing '_init]

--test-- "tween is exported into the user context" [function? :tween]
--test-- "tween is also reachable through the module" [same? :tween :easing/tween]

--test-- "every command documents itself" [
	missing: copy []
	foreach name all-commands [
		spec: spec-of get in easing name
		unless all [string? first spec  not empty? first spec][append missing name]
	]
	any [empty? missing  reform ["no description:" mold missing]]
]

;; The descriptions are used in the README, where an unquoted `*` of a formula
;; would be taken for emphasis.
--test-- "formulas in descriptions are quoted for Markdown" [
	bad: copy []
	foreach name all-commands [
		text: copy first spec-of get in easing name
		unless parse text [any [#"`" thru #"`" | not [#"*" | "y ="] skip]] [append bad name]
	]
	any [empty? bad  reform ["not quoted:" mold bad]]
]

;;=============================================================================
group "Endpoints"
;;=============================================================================

;; Every curve is normalized: f(0) = 0 and f(1) = 1. A few land there only to
;; within floating point noise, hence the tolerance.
foreach name all-commands [
	f: get in easing name
	--test-- ajoin [name " f(0) = 0"] [about? (f 0.0) 0.0 1e-14]
	--test-- ajoin [name " f(1) = 1"] [about? (f 1.0) 1.0 1e-14]
]

;;=============================================================================
group "Known values"
;;=============================================================================

--test-- "linear is the identity"   [0.5     = easing/linear   0.5]
--test-- "in-quad 0.5 = 0.5^^2"     [0.25    = easing/in-quad  0.5]
--test-- "in-cubic 0.5 = 0.5^^3"    [0.125   = easing/in-cubic 0.5]
--test-- "in-quart 0.5 = 0.5^^4"    [0.0625  = easing/in-quart 0.5]
--test-- "in-quint 0.5 = 0.5^^5"    [0.03125 = easing/in-quint 0.5]
--test-- "out-quad 0.5"             [0.75    = easing/out-quad 0.5]
--test-- "out-quint 0.5"            [about? (easing/out-quint 0.5) 0.96875 1e-12]
--test-- "in-sine 0.5 = 1 - sin(pi/4)" [about? (easing/in-sine 0.5) 0.292893218813452 1e-12]
--test-- "in-out-sine 0.5"          [about? (easing/in-out-sine 0.5) 0.5 1e-12]

;; in-out-quint was missing from the pre-conversion extension - it was
;; implemented in C but never made it into the command table.
--test-- "in-out-quint 0.25" [about? (easing/in-out-quint 0.25) 0.015625 1e-12]
--test-- "in-out-quint 0.50" [about? (easing/in-out-quint 0.50) 0.5      1e-12]
--test-- "in-out-quint 0.75" [about? (easing/in-out-quint 0.75) 0.984375 1e-12]

;; Each polynomial in-out curve is the matching in-* curve compressed into the
;; first half, which is what pins every one of them to a distinct slot.
foreach [both half] [
	in-out-quad  in-quad
	in-out-cubic in-cubic
	in-out-quart in-quart
	in-out-quint in-quint
][
	f-both: get in easing both
	f-half: get in easing half
	--test-- ajoin [both " 0.25 = (" half " 0.5) / 2"] [
		about? (f-both 0.25) ((f-half 0.5) / 2) 1e-12
	]
]

;; The second halves, as the descriptions state them. The formula is checked
;; against the curve, and the description for containing that formula.
foreach [name formula code] [
	in-out-quart "y = -(1/2)((2x-2)^^4 - 2)" [
		-0.5 * ((((2 * x) - 2) ** 4) - 2)
	]
	in-out-back  "y = (1/2)*(1-((2-2x)^^3-(2-2x)*sin((2-2x)*pi))+1)" [
		f: 2 - (2 * x)
		0.5 * (2 - ((f ** 3) - (f * sin (f * pi))))
	]
][
	fun: get in easing name
	--test-- ajoin [name " is described by its formula"] [
		did find first spec-of :fun formula
	]
	--test-- ajoin [name " follows its formula over [0.5, 1]"] [
		bad: none
		foreach x [0.5 0.6 0.75 0.9 1.0][
			unless about? (fun x) (do bind code 'x) 1e-12 [bad: x]
		]
		any [none? bad  reform ["differs at x =" bad]]
	]
]

;;=============================================================================
group "Midpoints"
;;=============================================================================

foreach name [in-out-quad in-out-cubic in-out-quart in-out-quint in-out-sine in-out-circ in-out-bounce in-out-back in-out-elastic][
	f: get in easing name
	--test-- ajoin [name " f(0.5) = 0.5"] [about? (f 0.5) 0.5 1e-12]
]

;;=============================================================================
group "Overshoot"
;;=============================================================================

;; The back curves are meant to leave the unit range - that is the effect.
--test-- "in-back undershoots below 0"   [0.0 > easing/in-back  0.5]
--test-- "out-back overshoots above 1"   [1.0 < easing/out-back 0.5]
--test-- "in-out-back undershoots early" [0.0 > easing/in-out-back 0.25]
--test-- "in-out-back overshoots late"   [1.0 < easing/in-out-back 0.75]

;; Bounce is not monotonic - it must come back down somewhere.
--test-- "out-bounce dips between its bounces" [
	;; the first bounce peaks just before 4/11 and falls back after it
	(easing/out-bounce 0.4) < (easing/out-bounce 0.36)
]

;;=============================================================================
group "Curve sampling"
;;=============================================================================

either quick? [
	--skip-- "sampled sweep (--quick)"
][
	;; 101 samples across the unit range. Catches a swapped table entry that
	;; the endpoint tests would miss, since every curve shares f(0) and f(1).
	foreach name monotonic-commands [
		f: get in easing name
		--test-- ajoin [name " rises monotonically over [0, 1]"] [
			prev: -1.0
			bad:  none
			repeat i 101 [
				t: (i - 1) / 100.0
				v: f t
				if all [
					none? bad
					any [
						v < (prev - 1e-12)
						v < -1e-12
						v > (1 + 1e-12)
					]
				][	bad: t ]
				prev: v
			]
			any [none? bad  reform ["misbehaved at t =" bad]]
		]
	]

	;; No two commands may compute the same curve - that is what a duplicated
	;; entry in the dispatch table would look like from Rebol.
	--test-- "no two commands compute the same curve" [
		seen: copy []
		dup:  none
		foreach name all-commands [
			f: get in easing name
			samples: copy []
			foreach t [0.1 0.3 0.5 0.7 0.9][append samples round/to f t 1e-9]
			either find/only seen samples [
				unless dup [dup: name]
			][	append/only seen samples ]
		]
		any [none? dup  reform ["duplicated curve:" dup]]
	]
]

;;=============================================================================
group "tween"
;;=============================================================================

--test-- "tween integer!" [25    = tween 0 100 0.5 'in-quad]
--test-- "tween decimal!" [about? (tween 0.0 10.0 0.5 'linear) 5.0 1e-12]
--test-- "tween pair!"    [50x25 = tween 0x0 100x50 0.5 'in-out-sine]
--test-- "tween tuple!"   [63.63.63 = tween 0.0.0 255.255.255 0.25 'linear]
--test-- "tween at t = 0" [0   = tween 0 100 0.0 'linear]
--test-- "tween at t = 1" [100 = tween 0 100 1.0 'linear]
--test-- "tween keeps the type of the first value" [integer? tween 0 100 0.5 'in-quad]
--test-- "tween follows the named curve" [
	;; in-quad at 0.5 is 0.25, so a quarter of the way and not half
	all [
		25 = tween 0 100 0.5 'in-quad
		50 = tween 0 100 0.5 'linear
		75 = tween 0 100 0.5 'out-quad
	]
]
--test-- "tween reaches every curve by name" [
	bad: copy []
	foreach name all-commands [
		unless number? attempt [tween 0.0 1.0 0.5 name] [append bad name]
	]
	any [empty? bad  reform ["unreachable through tween:" mold bad]]
]

;;=============================================================================
group "Refusals"
;;=============================================================================

--rejects-- "an integer argument"         [easing/linear 1]
--rejects-- "a string argument"           [easing/in-quad "x"]
--rejects-- "a none argument"             [easing/in-quad none]
--rejects-- "tween with an integer t"     [tween 0 100 1 'linear]
--rejects-- "tween with an unknown curve" [tween 0 100 0.5 'in-nonsense]
--rejects-- "a command which does not exist" [easing/in-out-nonsense 0.5]

summary
