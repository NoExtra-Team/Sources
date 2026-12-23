***************************************
* // LOADER.PRG                    // *
***************************************
  OPT "+oall" ; All optimisations ON  *
  OPT "+o2"   ; Warnings ON           *
  OPT "~op"   ; Extended debug OFF    *
  OPT "~o10"  ; Use short format      *
***************************************

 TEXT 

Begin:
	bra.s	execute 
	dc.b	"PULSTAR / SECTOR ONE / MENU NO*EXTRA*12 - 12.2026",$0 
execute:
	move.l  4(sp),a5                 ; Address to basepage
	move.l  $0c(a5),d0               ; Length of TEXT segment
	add.l   $14(a5),d0               ; Length of DATA segment
	add.l   $1c(a5),d0               ; Length of BSS segment
	add.l   #$1000,d0                ; Length of stackpointer
	add.l   #$100,d0                 ; Length of basepage
	move.l  a5,d1                    ; Address to basepage
	add.l   d0,d1                    ; End of program
	and.l   #-2,d1                   ; Make address even
	move.l  d1,sp                    ; New stackspace
	move.l  d0,-(sp)                 ;
	move.l  a5,-(sp)                 ;
	move.w  d0,-(sp)                 ;
	move.w  #$4a,-(sp)               ; Mshrink()
	trap    #1                       ;
	lea     12(sp),sp                ;
launch_menu:
	move.l  #null,-(a7)              ;
	move.l  #null,-(a7)              ;
	pea     menu(pc)                 ;
	move.w  #0,-(a7)                 ;
	move.w  #$4b,-(a7)               ; Pexec()
	trap    #1                       ;
	adda.l  #$e,a7                   ;
.test_key:
	clr.l   d0                       ;
	move.w  $7f000,d0                ;
	cmpi.w  #$1E,d0                  ; '30' = ESCAPE key = get out !
	beq     escape                   ;
.print_Loading:
	move.l	d0,-(a7)                 ;
	pea prompt(pc)                   ;
	move.w #9,-(a7)                  ; C_conws()
	trap #1                          ;
	addq.l #6,a7                     ;
	move.l	(a7)+,d0                 ;
.seek_prog:
	lsl.l   #2,d0                    ; mulu    #4,d0 * for pos to tab
	lea     list_prog,a0             ;
	adda.l  d0,a0                    ;
	move.l  (a0),d0                  ;
.load_and_launch_it:
	move.l  #null,-(a7)              ;
	move.l  #null,-(a7)              ;
	move.l  d0,-(a7)                 ;
	move.w  #0,-(a7)                 ;
	move.w  #$4b,-(a7)               ; Pexec()
	trap    #1                       ;
	adda.l  #$e,a7                   ;
.loop_this:
	bra     launch_menu
escape:
	clr.w   -(sp)                    ; Pterm()
	trap    #1                       ;

	DATA

menu:	even
	dc.b	"EXTRA_12.TOS"

prog_F01:	dc.b	"DEMO_F6.PRG"
prog_F02:	dc.b	"INTRO.PRG"
prog_F03:	dc.b	"EAGLES16.PRG"
prog_F04:	dc.b	"IMMORTAL.PRG"
prog_F05:	dc.b	"PLASMKIK.PRG"
prog_F06:	dc.b	"CD32B.PRG" 
prog_F07:	dc.b	"TNPGA.PRG" 
prog_F08:	dc.b	"TWILIGHT.PRG"
prog_F09:	dc.b	"TINY_CLN.PRG"
prog_F10:	dc.b	"RENZO.PRG"
	even

list_prog:
	dc.l	prog_F01
	dc.l	prog_F02
	dc.l	prog_F03
	dc.l	prog_F04
	dc.l	prog_F05
	dc.l	prog_F06
	dc.l	prog_F07
	dc.l	prog_F08
	dc.l	prog_F09
	dc.l	prog_F10

prompt:
	dc.b 'Loading...',$0
null:
	dc.l	$0
	even

	END
