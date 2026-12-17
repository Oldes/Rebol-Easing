//
// Project: Rebol/Easing extension
// SPDX-License-Identifier: Unlicense
// ===========================================================================
// Initialization of the Easing extension.
//
//   REB_EXT defined ... standalone easing-x64.rebx
//   REB_EXT absent .... compiled into the host
//
// The entry points (RX_Init, RX_Quit, RX_Abi, RX_Call of the library build,
// OS_Init_Ext_Easing of the embedded one) are generated into gen-easing.c.
//

#include "gen-easing.h"


// Called from the generated `_init` command when the module body evaluates.
// There are no handle types to register and no state to prepare.
//
// Returns plain TRUE/FALSE, NOT an RXR_* code: RXR_FALSE is 3, which is
// truthy in C. The generated handler raises an error on FALSE, so the import
// fails.
int Easing_Init(void) {
	return TRUE;
}
