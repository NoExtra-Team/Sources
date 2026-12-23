**********************************
* MENUXI.PRG                     *
**********************************
* // Intro Code version 0.35	// *
* // Original code : Atomus		// *
* // Gfx logo 	   : Mister.A	// *
* // Gfx font      : Mister.A	// *
* // Music 	       : AF/MPS		// *
* // Release date  : 23/11/23	// *
**********************************
	OPT	c+ ; Case sensitivity on   *
	OPT	d- ; Debug off             *
	OPT	o- ; All optimisations off *
	OPT	w- ; Warnings off          *
	OPT	x- ; Extended debug off    *
**********************************

	SECTION	TEXT

***********************************************************
SEEMYVBL	equ 1     ; if you press ALT key
			  ; 0 = see CPU & 1 = see nothing
DEBUG	equ 1     ; if you press ALT key
			  ; 1 = see CPU & 1 = see nothing			  
***********************************************************

	move.l  4(sp),a5                ; address to basepage
	move.l  $0c(a5),d0              ; length of text segment
	add.l   $14(a5),d0              ; length of data segment
	add.l   $1c(a5),d0              ; length of bss segment
	add.l   #$1000,d0               ; length of stackpointer
	add.l   #$100,d0                ; length of basepage
	move.l  a5,d1                   ; address to basepage
	add.l   d0,d1                   ; end of program
	and.l   #-2,d1                  ; make address even
	move.l  d1,sp                   ; new stackspace

	move.l  d0,-(sp)                ; mshrink()
	move.l  a5,-(sp)                ;
	move.w  d0,-(sp)                ;
	move.w  #$4a,-(sp)              ;
	trap    #1                  	  ;
	lea 	12(sp),sp                 ;  
	
	clr.l	-(sp)
	move.w	#32,-(sp)
	trap	#1
	addq.l	#6,sp
	move.l	d0,Save_stack

	bsr	clear_bss

	IFEQ	DEBUG
	bsr	Init_screens
	ENDC

	bsr	Save_and_init_a_st

	bsr	Init
	
******************************************************************************

default_loop:
	bsr	Wait_vbl

 IFEQ	SEEMYVBL
	move.l Default_palette,$ffff8240.w ; init line of CPU
 ENDC

* Put your code here !
* >

	lea	Default_palette(pc),a0       ; Put palette
	lea	$ffff8240.w,a1               ;
	movem.l	(a0),d0-d7               ;
	movem.l	d0-d7,(a1)               ;

	bsr	flip_screen

; Seek Function Key from the keyboard (59 .. 68 / $3B .. $44)
	moveq	#0,d0
	move.l	#1,$40.w                 ; ESCAPE Key setted by default
	moveq	#59,d1                     ;
	move.b	$fffffc02.w,d0
	cmp.b	#59,d0                     ; F1 .. F9 pressed ?
	blt.s	.noFunctionKey
	cmp.b	#68-1,d0
	bgt.s	.noFunctionKey
.loopF:                            ; Yep !
	add.l	#1,$40.w
	cmp.b	d0,d1
	beq.w	functionKeyPressed         ; Find it !
	add		#1,d1
	bra.s	.loopF
.noFunctionKey:
; SPACE BAR
	cmp.b	#57,d0                     ; SPACE
	bne.s	.no_space
	move.l	#33,$40.w
	bra.w	functionKeyPressed         ; Find it !
.no_space:

* <

 IFEQ	SEEMYVBL
	cmp.b #$38,$fffffc02.w           ; ALT key pressed ?
	bne.s .next_key                  ;
	move.b	#7,$ffff8240.w           ; See the rest of CPU (pink color used)
.next_key:                         ;
 ENDC

	cmp.b	#$1,$fffffc02.w            ; ESCAPE Key pressed ?
	beq.s	functionKeyPressed

	bra	default_loop                 ; Loop...

functionKeyPressed:                ; Function Keys pressed

******************************************************************************

	bsr	Restore_st

	move.l	Save_stack,-(sp)
	move.w	#32,-(sp)
	trap	#1
	addq.l	#6,sp

	clr.w	-(sp)
	trap	#1

************************************************
*                                              *
*               Sub Routines                   *
*                                              *
************************************************
Vbl:
	st	Vsync

	move.l	a0,-(a7)
	clr.b	(tacr).w		; stop timer A
	lea	topbord(pc),a0
	move.l	a0,$134.w		; timer A vector
	move.b	#99,(tadr).w		; countdown value for timer A
	move.b	#4,(tacr).w		; delay mode, clock divided by 50
	move.l	(a7)+,a0
	
	jsr 	(MUSIC+8)			; call music

	rte

Wait_vbl:
	move.l	a0,-(a7)
	lea	Vsync,a0
	sf	(a0)
.loop:	tst.b	(a0)
	beq.s	.loop
	move.l	(a7)+,a0
	rts

*********************************************
*                                           *
*********************************************

Init:
	movem.l	d0-d7/a0-a6,-(a7)
	jsr	Init_mscroll

	bsr	put_img_to_buffer

	bsr	fadeoff

 	lea	Default_palette(pc),a0       ; Put palette
	lea	$ffff8240.w,a1               ;
	movem.l	(a0),d0-d7               ;
	movem.l	d0-d7,(a1)               ;

	jsr	MUSIC+0			; init music

	lea	Vbl(pc),a0
	move.l	a0,$70.w

	movem.l	(a7)+,d0-d7/a0-a6
	rts

************************************************
*                                              *
************************************************

Save_and_init_a_st:
	move #$2700,sr
		
	lea	Save_all,a0
	move.b	$fffffa03.w,(a0)+
	move.b	$fffffa07.w,(a0)+
	move.b	$fffffa09.w,(a0)+
	move.b	$fffffa11.w,(a0)+
	move.b	$fffffa13.w,(a0)+
	move.b	$fffffa15.w,(a0)+
	move.b	$fffffa17.w,(a0)+
	move.b	$fffffa19.w,(a0)+

	move.b	$fffffa1b.w,(a0)+
	move.b	$fffffa1d.w,(a0)+
	move.b	$fffffa1f.w,(a0)+
	move.b	$fffffa21.w,(a0)+

	move.b	$ffff8201.w,(a0)+
	move.b	$ffff8203.w,(a0)+
	move.b	$ffff820a.w,(a0)+
	move.b	$ffff820d.w,(a0)+
	
	move.b	$ffff8260.w,(a0)+

	lea	Save_rest,a0
	move.l	$068.w,(a0)+	
	move.l	$070.w,(a0)+	
	move.l	$110.w,(a0)+	
	move.l	$114.w,(a0)+	
	move.l	$118.w,(a0)+	
	move.l	$120.w,(a0)+	
	move.l	$134.w,(a0)+	
	move.l	$484.w,(a0)+	

	movem.l	$ffff8240.w,d0-d7
	movem.l	d0-d7,(a0)

	bclr	#3,$fffffa17.w

	sf	$ffff8260.w

	clr.b	$fffffa07.w 
	clr.b	$fffffa09.w 

	move.b	#%00100000,(iera).w	; enable timer A
	move.b	#%00100000,(imra).w
	and.b	#%00010000,(ierb).w	; disable all except timer D
	and.b	#%00010000,(imrb).w
	or.b	#%01000000,(ierb).w	; enable keyboard
	or.b	#%01000000,(imrb).w
	clr.b	(tacr).w		; timer A off
	lea	my_hbl(pc),a0
	move.l	a0,$68.w		; horizontal blank
	lea	topbord(pc),a0
	move.l	a0,$134.w		; timer A vector
	
	stop	#$2300

	MOVEA.L   $44E.W,A0 
	MOVE.W    #$1F3F,D0 
.clr: CLR.L     (A0)+ 
  DBF       D0,.clr

	clr.b	$484.w		; No bip,no repeat.
			
	bsr	hide_mouse

	bsr	flush
	move.b	#$12,d0
	bsr	setkeyboard
	rts

***************************************************************
*                                                             *
*          < Here is the top and lower border rout >          *
*                                                             *
***************************************************************
herz = $FFFF820A
iera = $FFFFFA07
ierb = $FFFFFA09
isra = $FFFFFA0F
isrb = $FFFFFA11
imra = $FFFFFA13
imrb = $FFFFFA15
tacr = $FFFFFA19
tadr = $FFFFFA1F

my_hbl	rte

topbord:
	move.l	a0,-(a7)
	move	#$2100,sr
	stop	#$2100			; sync with interrupt
	clr.b	(tacr).w		; stop timer A
	dcb.w	78,$4E71		; 78 nops
	clr.b	(herz).w		; 60 Hz
	dcb.w	18,$4E71		; 18 nops
	move.b	#2,(herz).w		; 50 Hz
	lea	botbord(pc),a0
	move.l	a0,$134.w		; timer A vector
	move.b	#178,(tadr).w		; countdown value for timer A
	move.b	#7,(tacr).w		; delay mode, clock divided by 200
	move.l	(a7)+,a0
	bclr.b	#5,(isra).w		; clear end of interrupt flag
	rte

botbord:
	move	#$2100,sr
	stop	#$2100			; sync with interrupt
	clr.b	(tacr).w		; stop timer A
	dcb.w	78,$4E71		; 78 nops
	clr.b	(herz).w		; 60 Hz
	dcb.w	18,$4E71		; 18 nops
	move.b	#2,(herz).w		; 50 Hz
	bclr.b	#5,(isra).w

	movem.l	a0-a1,-(a7)
	lea       Logo_palette,a0
	lea       $ffff8240.w,a1
	move.w    (a0)+,16(a1)
	move.w    (a0)+,18(a1)
	move.w    (a0)+,20(a1)
	move.w    (a0)+,22(a1)
	move.w    (a0)+,24(a1)
	move.w    (a0)+,26(a1)
	move.w    (a0)+,28(a1)
	move.w    (a0)+,30(a1)
	movem.l	(a7)+,a0-a1
	rte
	
***************************************************************
*                                                             *
***************************************************************

Restore_st:
	move #$2700,sr

	jsr	MUSIC+4			; de-init music

	lea       $ffff8800.w,a0
	move.l    #$8000000,(a0)
	move.l    #$9000000,(a0)
	move.l    #$a000000,(a0)
	
	lea	Save_all,a0
	
	move.b	(a0)+,$fffffa03.w
	move.b	(a0)+,$fffffa07.w
	move.b	(a0)+,$fffffa09.w
	move.b	(a0)+,$fffffa11.w
	move.b	(a0)+,$fffffa13.w
	move.b	(a0)+,$fffffa15.w
	move.b	(a0)+,$fffffa17.w
	move.b	(a0)+,$fffffa19.w

	move.b	(a0)+,$fffffa1b.w
	move.b	(a0)+,$fffffa1d.w
	move.b	(a0)+,$fffffa1f.w
	move.b	(a0)+,$fffffa21.w
	
	move.b	(a0)+,$ffff8201.w
	move.b	(a0)+,$ffff8203.w
	move.b	(a0)+,$ffff820a.w
	move.b	(a0)+,$ffff820d.w
	
	move.b	(a0)+,$ffff8260.w

	lea	Save_rest,a0

	move.l	(a0)+,$068.w
	move.l	(a0)+,$070.w
	move.l	(a0)+,$110.w
	move.l	(a0)+,$114.w
	move.l	(a0)+,$118.w
	move.l	(a0)+,$120.w
	move.l	(a0)+,$134.w
	move.l	(a0)+,$484.w

	movem.l	(a0),d0-d7
	movem.l	d0-d7,$ffff8240.w

	bset.b #3,$fffffa17.w

	stop	#$2300

	bsr	flush
	move.b	#8,d0
	bsr	setkeyboard	
	
	bsr	show_mouse

	move.b	Video,$ffff8260.w

	move.w	#$25,-(a7)
	trap	#14
	addq.w	#2,a7
	rts

************************************************
*                                              *
************************************************

	IFEQ	DEBUG
PATTERN		equ $00000000 	  ; To see the screen plan
			  ; put $0 to see nothing
			  ; put $010f to see lines
Init_screens:
	move.w	#$070,$ffff8240.w

	movem.l	d0-d7/a0-a6,-(a7)

	move.l	#Anime_screen,d0
	add.w	#$ff,d0
	sf	d0
	move.l	d0,Anime_scr

	movea.l	Anime_scr,a6
	move.l	#Anime_screen_len/4-1,d1
.cls:
	move.l	#PATTERN,(a6)+
	dbra	d1,.cls

	movem.l	(a7)+,d0-d7/a0-a6
	rts
	ENDC

************************************************
*                                              *
************************************************

hide_mouse:
	movem.l	d0-d2/a0-a2,-(sp)
	dc.w	$a00a
	movem.l	(sp)+,d0-d2/a0-a2
	rts

show_mouse:
	movem.l	d0-d2/a0-a2,-(sp)
	dc.w	$A009
	movem.l	(sp)+,d0-d2/a0-a2
	rts

flush:	lea	$FFFFFC00.w,a0
.flush:	move.b	2(a0),d0
	btst	#0,(a0)
	bne.s	.flush
	rts

setkeyboard:
.wait:	btst	#1,$fffffc00.w
	beq.s	.wait
	move.b	d0,$FFFFFC02.w
	rts

clear_bss:
	lea	bss_start,a0
.loop:	clr.l	(a0)+
	cmp.l	#bss_end,a0
	blt.s	.loop
	rts

************************************************
*                                              *
************************************************

;Fades all colours to black (ST FM only)
;ENTRY Colour palette holds current colours
;      Supervisor mode enabled
;EXIT  Colour palette set to all black

fadeoff:
	move.w	#8-1,d0	Maximum of 8 stages
.loop1 	move.w	#16-1,d1	16 colours!
	move.l	#$ffff8240,a0	offset of palette
.loop2	move.w	(a0),d2
	andi.w	#$777,d2	Eliminate garbage
	move.w	d2,d3
	andi.w	#$F,d2	d2 contains B value
	lsr.w	#4,d3
	move.w	d3,d4
	andi.w	#$F,d3	d3 contains G value
	lsr.w	#4,d4
	andi.w	#$F,d4	d4 contains R value

	tst.w	d2
	beq.s	.end1	B already zero
	subq.w	#1,d2
.end1	tst.w	d3
	beq.s	.end2	G already zero
	subq.w	#1,d3
.end2	tst.w	d4
	beq.s	.end3	R already zero
	subq.w	#1,d4
.end3	lsl.w	#8,d4
	lsl.w	#4,d3
	or.w	d4,d2
	or.w	d3,d2	D2 now contains RGB value
	move.w	d2,(a0)+
	dbra	d1,.loop2	Next colour

	move.l	$466,d5
	addq.l	#2,d5	Speed of fade (#1=fast)
.vblank	cmp.l	$466,d5	Wait for vertical blank
	bgt.s	.vblank
	dbra	d0,.loop1	Next stage
	rts

 include "SCROL8x6.ASM"
 include "PRINT8x8.ASM"

put_img_to_buffer:
* Decompact datas
	IFEQ	DEBUG
	move.w	#$f00,$ffff8240.w
	ENDC

	move.l	#VAGUES,a0	;	datas vagues compressed
	move.l	#Buffer_lz77,a1	;	buffer destination
	jsr	lz4_depack	; decompress data in a0 -> a1

* Copy to screen buffer
	IFEQ	DEBUG
	move.w	#$00f,$ffff8240.w
	ENDC

* calc new screen address from BSS
	lea	Buffer_Screens,a0	;get buffer of 32000
	move.l	a0,d0
	clr.b	d0		;make screen on 256 byte boundary
	move.l	d0,Anime_scr	;save it
	
	move.w	#0,CPT_VAGUES
  move.l	#Buffer_lz77,a0

	move.l	d0,Zorro_dest
	movea.l	Zorro_dest,a4

do_wave:
	movea.l   Zorro_dest,a1
	lea       160*8(a1),a1 
	lea       160*127(a1),a2
.copy1p:
	movem.l   (a0)+,d0-d7 
	movem.l   d0-d7,(a1)
	lea       32(a1),a1 
	cmpa.l    a1,a2
	bne.s     .copy1p

	movea.l	Zorro_dest,a2
	lea	160*134(a2),a2
	movea.l	a2,a1
	moveq.w	#126,d6
.boucle:
	rept	40
	move.l	(a2)+,(a1)+
	endr
	lea	-$140(a2),a2
	dbra	d6,.boucle

* Put text
	movem.l	d0-d7/a0-a6,-(a7)
	jsr	print_text
	movem.l	(a7)+,d0-d7/a0-a6

* Put little noextra logo
	movem.l	d0-d7/a0-a6,-(a7)
	move.l	#LogoNoEx,a0              ; image source
	move.w	#280,d2                    ; pos X in the picture
	move.w	#0,d3                    ; pos Y in the picture
	move.w	#40,d4                ; WIDTH of bloc
	move.w	#7,d5                ; HEIGHT of bloc
	move.w	#4,d6                    ; Number of plane
	movea.l	Zorro_dest,a1                 ; screen destination
	move.w	#280,d0                  ; pos X in the screen
	move.w	#270-1-7-1,d1                    ; pos Y in the screen
	jsr	DoBLiTTER__Operation         ; put a sprite 4 bitplanes
	movem.l	(a7)+,d0-d7/a0-a6

	add.l	#160*320,a4
	move.l	a4,Zorro_dest

	add.w	#1,CPT_VAGUES
	cmp.w	#20,CPT_VAGUES
	ble	do_wave

	IFEQ	DEBUG
	move.w	#$fff,$ffff8240.w
	ENDC
	rts

flip_screen:
	movem.l	d0-d1/a0,-(sp)

	move.w	screen_number,d0
	cmp.w	#20-1,d0 ; Number of screen - 1
	bne.s	.no_reset
	move.w	#0,screen_number
.no_reset:
	and.l	#$ff,d0
	mulu	#(160*320),d0
	move.l	Anime_scr,a0
	add.l	d0,a0
	move.l	a0,d0
	add.w	#1,screen_number

	move.b	d0,d1                    ; Put physical Screen
	lsr.w #8,d0                      ;
	move.b	d0,$ffff8203.w           ;
	swap d0                          ;
	move.b	d0,$ffff8201.w           ;
	move.b	d1,$ffff820d.w           ;

	move.l	a0,Zorro_scr1
	jsr	Mscroll

	movem.l	(sp)+,d0-d1/a0
	rts

 include "LZ4_183.ASM"
 include "OPERBLIT.ASM"           ; display a sprite in 4 bitplanes

******************************************************************
	SECTION	DATA
******************************************************************

Default_palette:
	dc.w	$0023,$0133,$0143,$0123,$0034,$0054,$0044,$0064
	dcb.w	8,$777
Logo_palette
	dc.w	$0BB4,$033B,$0AA3,$0119,$022A,$0881,$0992,$055D

* Full data here :
* >

screen_number:
	dc.w	0

*

CPT_VAGUES:
	dc.w	0
VAGUES: ; 127*320*20
	incbin	"QED.LZ4"
	even

*

LogoNoEx:	even
	incbin	"LOGO.IMG"

* <

MUSIC: 		; Not compressed please !
	incbin	E*.snd
	even

******************************************************************
	SECTION	BSS
******************************************************************

bss_start:

* Full data here :
* >


* <

Vsync:
	ds.w	1
Save_stack:
	ds.l	1

Save_all:
	ds.b	8	* Mfp : fa03.w -> fa19.w
	ds.b	4	* Mfp : fa1b.w -> fa21.w
	ds.b	4	* Video : f8201.w -> f820d.w
Video:
	ds.b	1	* Video : f8260.w
	ds.w	1	* coolness guys !

Save_rest:
	ds.l	1	* Autovector (HBL)
	ds.l	1	* Autovector (VBL)
	ds.l	1	* Timer D (USART timer)
	ds.l	1	* Timer C (200hz Clock)
	ds.l	1	* Keyboard/MIDI (ACIA) 
	ds.l	1	* Timer B (HBL)
	ds.l	1	* Timer A
	ds.l	1	* Output Bip Bop
Palette:
	ds.w	16	* Palette

Anime_scr:
	ds.l	1
Zorro_dest:
	ds.l	1
Zorro_scr1:
	ds.l	1
	even

bss_end:

	IFEQ	DEBUG
Anime_screen:	
	ds.b	256
	ENDC
Buffer_Screens:	
	ds.b	160*200*20 ; 640 000
	ds.b	160*120*20 ; 384 000
	IFEQ	DEBUG
Anime_screen_len:	equ	*-Buffer_Screens
	ENDC

Buffer_lz77:
	ds.b	160*127*20 ; 406 400
	even

******************************************************************
	END
******************************************************************
