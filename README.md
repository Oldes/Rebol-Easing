[![rebol-easing](https://github.com/user-attachments/assets/f012f01b-7185-4431-a6f6-27127702f412)](https://github.com/Oldes/Rebol-Easing)

[![Rebol-Easing CI](https://github.com/Oldes/Rebol-Easing/actions/workflows/main.yml/badge.svg)](https://github.com/Oldes/Rebol-Easing/actions/workflows/main.yml)
[![Gitter](https://badges.gitter.im/rebol3/community.svg)](https://app.gitter.im/#/room/#Rebol3:gitter.im)
[![Zulip](https://img.shields.io/badge/zulip-join_chat-brightgreen.svg)](https://rebol.zulipchat.com/)

# Rebol/Easing

Collection of easing functions for [Rebol3](https://github.com/Oldes/Rebol3).
Based on Warren Moore's code: https://github.com/warrenm/AHEasing

## Usage
```rebol
ease: import 'easing

;; Using helper `tween` function
;; getting values between 100 and 200 with an in-elastic easing
t: 0.0 loop 21 [
    print [t tab tween 100 200 t 'in-cubic]
    t: t + 0.05
]
;; getting values between black and red colors with an out-elastic easing
t: 0.0 loop 21 [
    print [t tab tween 0.0.0 255.0.0 t 'out-elastic]
    t: t + 0.05
]

;; Using easing natives directly:
probe ease/in-out-quad 0.4
```

## Graph example results

Images generated using [gen-graphs.r3](https://github.com/Oldes/Rebol-Easing/blob/master/.github/gen-graphs.r3) script.

### Easing quadratic
![quadratic](https://raw.githubusercontent.com/Oldes/Rebol-Easing/main/.github/1_ease_quad.png)
### Easing cubic
![cubic](https://raw.githubusercontent.com/Oldes/Rebol-Easing/main/.github/2_ease_cubic.png)
### Easing quartic
![quartic](https://raw.githubusercontent.com/Oldes/Rebol-Easing/main/.github/3_ease_quart.png)
### Easing sine
![sine](https://raw.githubusercontent.com/Oldes/Rebol-Easing/main/.github/4_ease_sine.png)
### Easing circular
![circular](https://raw.githubusercontent.com/Oldes/Rebol-Easing/main/.github/5_ease_circ.png)
### Easing exponential
![exponential](https://raw.githubusercontent.com/Oldes/Rebol-Easing/main/.github/6_ease_expo.png)
### Easing elastic
![elastic](https://raw.githubusercontent.com/Oldes/Rebol-Easing/main/.github/7_ease_elastic.png)
### Easing back
![back](https://raw.githubusercontent.com/Oldes/Rebol-Easing/main/.github/8_ease_back.png)
### Easing bounce
![bounce](https://raw.githubusercontent.com/Oldes/Rebol-Easing/main/.github/9_ease_bounce.png)


## Extension commands:


#### `linear` `:x`
Modeled after the line     `y = x`
* `x` `[decimal!]`

#### `in-quad` `:x`
Modeled after the parabola `y = x^2`
* `x` `[decimal!]`

#### `in-cubic` `:x`
Modeled after the cubic    `y = x^3`
* `x` `[decimal!]`

#### `in-quart` `:x`
Modeled after the quartic  `y = x^4`
* `x` `[decimal!]`

#### `in-quint` `:x`
Modeled after the quintic  `y = x^5`
* `x` `[decimal!]`

#### `in-sine` `:x`
Modeled after quarter-cycle of sine wave
* `x` `[decimal!]`

#### `in-circ` `:x`
Modeled after shifted quadrant IV of unit circle
* `x` `[decimal!]`

#### `in-expo` `:x`
Modeled after the exponential function `y = 2^(10(x - 1))`
* `x` `[decimal!]`

#### `in-elastic` `:x`
Modeled after the damped sine wave `y = sin(13pi/2*x)*pow(2, 10 * (x - 1))`
* `x` `[decimal!]`

#### `in-back` `:x`
Modeled after the overshooting cubic `y = x^3-x*sin(x*pi)`
* `x` `[decimal!]`

#### `in-bounce` `:x`
Modeled after the reversed bounce `y = 1 - out-bounce(1 - x)`
* `x` `[decimal!]`

#### `out-quad` `:x`
Modeled after the parabola `y = -x^2 + 2x`
* `x` `[decimal!]`

#### `out-cubic` `:x`
Modeled after the cubic    `y = (x - 1)^3 + 1`
* `x` `[decimal!]`

#### `out-quart` `:x`
Modeled after the quartic  `y = 1 - (x - 1)^4`
* `x` `[decimal!]`

#### `out-quint` `:x`
Modeled after the quintic  `y = (x - 1)^5 + 1`
* `x` `[decimal!]`

#### `out-sine` `:x`
Modeled after quarter-cycle of sine wave (different phase)
* `x` `[decimal!]`

#### `out-circ` `:x`
Modeled after shifted quadrant II of unit circle
* `x` `[decimal!]`

#### `out-expo` `:x`
Modeled after the exponential function `y = -2^(-10x) + 1`
* `x` `[decimal!]`

#### `out-elastic` `:x`
Modeled after the damped sine wave `y = sin(-13pi/2*(x + 1))*pow(2, -10x) + 1`
* `x` `[decimal!]`

#### `out-back` `:x`
Modeled after the overshooting cubic `y = 1-((1-x)^3-(1-x)*sin((1-x)*pi))`
* `x` `[decimal!]`

#### `out-bounce` `:x`
Modeled after the piecewise quadratic decaying bounce
* `x` `[decimal!]`

#### `in-out-quad` `:x`
Modeled after the piecewise parabola  `y = (1/2)((2x)^2)` for x [0, 0.5) and `y = -(1/2)((2x-1)*(2x-3) - 1)` for x [0.5, 1]
* `x` `[decimal!]`

#### `in-out-cubic` `:x`
Modeled after the piecewise cubic     `y = (1/2)((2x)^3)` for x [0, 0.5) and `y = (1/2)((2x-2)^3 + 2)` for x [0.5, 1]
* `x` `[decimal!]`

#### `in-out-quart` `:x`
Modeled after the piecewise quartic   `y = (1/2)((2x)^4)` for x [0, 0.5) and `y = -(1/2)((2x-2)^4 - 2)` for x [0.5, 1]
* `x` `[decimal!]`

#### `in-out-quint` `:x`
Modeled after the piecewise quintic   `y = (1/2)((2x)^5)` for x [0, 0.5) and `y = (1/2)((2x-2)^5 + 2)` for x [0.5, 1]
* `x` `[decimal!]`

#### `in-out-sine` `:x`
Modeled after half sine wave
* `x` `[decimal!]`

#### `in-out-circ` `:x`
Modeled after the piecewise circular function `y = (1/2)(1 - sqrt(1 - 4x^2))` for x [0, 0.5) and `y = (1/2)(sqrt(-(2x - 3)*(2x - 1)) + 1)` for x [0.5, 1]
* `x` `[decimal!]`

#### `in-out-expo` `:x`
Modeled after the piecewise exponential `y = (1/2)2^(10(2x - 1))` for x [0, 0.5) and `y = -(1/2)*2^(-10(2x - 1)) + 1` for x [0.5, 1]
* `x` `[decimal!]`

#### `in-out-elastic` `:x`
Modeled after the piecewise exponentially-damped sine wave `y = (1/2)*sin(13pi/2*(2*x))*pow(2, 10 * ((2*x) - 1))` for x [0, 0.5) and `y = (1/2)*(sin(-13pi/2*((2x-1)+1))*pow(2,-10(2*x-1)) + 2)` for x [0.5, 1]
* `x` `[decimal!]`

#### `in-out-back` `:x`
Modeled after the piecewise overshooting cubic function `y = (1/2)*((2x)^3-(2x)*sin(2*x*pi))` for x [0, 0.5) and `y = (1/2)*(1-((2-2x)^3-(2-2x)*sin((2-2x)*pi))+1)` for x [0.5, 1]
* `x` `[decimal!]`

#### `in-out-bounce` `:x`
Modeled after the bounce applied to each half of the range
* `x` `[decimal!]`


## Other extension values:
```rebol
tween: func [
	{Interpolates a value at t using easing function}
	val1     [number! pair! tuple!] "Value to interpolate from"
	val2     [number! pair! tuple!] "Value to interpolate to"
	t        [decimal!]             "Value from 0.0 to 1.0"
	ease     [any-word!]            "Easing function"
][
	t: self/:ease t
	to val1 add val1 * (1 - t) val2 * t
]
```
