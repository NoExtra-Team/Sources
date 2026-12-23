*********************************************************************
*     ORIGINAL CODE BY ATOMUS AND MODIFIED BY ZORRO 2/NOEXTRA       *
*********************************************************************
Play_Text_Circle:
      moveq     #0,d0 
      moveq     #0,d1 
      moveq     #0,d2 
      movea.l   PTR_ASCII(pc),a1
      move.b    TEST_CARAC(pc),d0
      tst.b     d0
      bne.s     .yes_text 
.reset_text:
      move.b    #8,d0 
      movea.l   PTR_TEXTE_CIRCLE(pc),a0
      move.b    (a0)+,d1
      tst.b     (a0)
      bne.s     .no_reset_text
      lea       TEXTE_CIRCLE(pc),a0
.no_reset_text:
      move.l    a0,PTR_TEXTE_CIRCLE
      lea       ASCII(pc),a1
      lea       CHARACTERS(pc),a2
      move.b    0(a2,d1.w),d1 
      ext.w     d1
      asl.w     #3,d1 
      lea       0(a1,d1.w),a1 
      moveq     #0,d1 
.yes_text:
      move.b    (a1)+,d1
      move.l    a1,PTR_ASCII
      subi.b    #1,d0 
      move.b    d0,TEST_CARAC
.ascii:
      lea       ASCII(pc),a0
      moveq     #13*8-1,d0 
lp_ascii:
      move.b    -(a0),1(a0) 
      dbf       d0,lp_ascii
      move.b    d1,(a0) 
.display_text:
      lea       COURBES(pc),a1
      move.l    #buffer_Circle,a2
      moveq     #13*8,d7 ; for each blocs of 8 pixels
loop_circle:
      movem.l   (a1)+,d0-d3
      lea       0(a2,d0.w),a3 
      swap      d0
      btst      #7,(a0) 
      beq.s     .no_l1 
      bset      d0,(a3) 
      bra.s     .yes_1 
.no_l1:bclr     d0,(a3) 
.yes_1:lea      0(a2,d1.w),a3 
      swap      d1
      btst      #6,(a0) 
      beq.s     .no_l2 
      bset      d1,(a3) 
      bra.s     .yes_l2 
.no_l2:bclr     d1,(a3) 
.yes_l2:lea     0(a2,d2.w),a3 
      swap      d2
      btst      #5,(a0) 
      beq.s     .no_l3 
      bset      d2,(a3) 
      bra.s     .yes_l3 
.no_l3:bclr     d2,(a3) 
.yes_l3:lea     0(a2,d3.w),a3 
      swap      d3
      btst      #4,(a0) 
      beq.s     .no_l4 
      bset      d3,(a3) 
      bra.s     .yes_l4 
.no_l4:bclr     d3,(a3) 
.yes_l4:movem.l (a1)+,d0-d3
      lea       0(a2,d0.w),a3 
      swap      d0
      btst      #3,(a0) 
      beq.s     .no_l5 
      bset      d0,(a3) 
      bra.s     .yes_l5 
.no_l5:bclr     d0,(a3) 
.yes_l5:lea     0(a2,d1.w),a3 
      swap      d1
      btst      #2,(a0) 
      beq.s     .no_l6 
      bset      d1,(a3) 
      bra.s     .yes_l6 
.no_l6:bclr     d1,(a3) 
.yes_l6:lea     0(a2,d2.w),a3 
      swap      d2
      btst      #1,(a0) 
      beq.s     .no_l7 
      bset      d2,(a3) 
      bra.s     .yes_l7 
.no_l7:bclr     d2,(a3) 
.yes_l7:lea     0(a2,d3.w),a3 
      swap      d3
      btst      #0,(a0) 
      beq.s     .no_l8 
      bset      d3,(a3) 
      bra.s     .yes_l8 
.no_l8:bclr     d3,(a3) 
.yes_l8:lea     1(a0),a0
      dbf       d7,loop_circle
.recopy_from_buffer:
      move.l	#buffer_Circle,a0 ; FROM ADRESS DATA
      move.w	#112-8*2,d2       ; LEFT FROM ADRESS DATA
      move.w	#0,d3             ; TOP FROM ADRESS DATA
      move.w	#16*8,d4          ; WIDTH of bloc
      move.w	#75,d5            ; HEIGHT of bloc
      move.w	#1,d6             ; Number of plane
      ; Destination 1st Screen adress
      move.l	physique,a1       ; TO ADRESS SCREEN
      addq.w	#6,a1             ; ADD BITPLANE
      move.w	#112-8*2,d0       ; LEFT TO ADRESS SCREEN
      move.w	#190,d1           ; TOP TO ADRESS SCREEN
      bsr	DoBLiTTER__Operation  ; Launch blitter operation
      rts 

PTR_ASCII:
	dc.l	ASCII 
TEST_CARAC:
	dc.w	0
PTR_TEXTE_CIRCLE:
	dc.l	TEXTE_CIRCLE 
TEXTE_CIRCLE:
* ! "'(),-.:?ABCDEFGHIJKLMNOPQRSTUVWXYZ
	dc.b	"     WELCOME BACK TO THIS TWELFTH EXTRA MENU COMPILATION DISK BY THE NOEXTRA-TEAM THIS YEAR!                   "
	dc.b	"THIS MENU WAS CODED BY ZORRO II, NOEXTRA LOGO AND FONT DONE BY MISTER.A, SOUNDCHIP MUSIC BY LAP FROM NEXT AND A SPECIAL AND LIGHT LOADER GIVEN BY PULSTAR OF SECTOR ONE.    "
	dc.b	"ALL STUFFS COME FROM FLOPPY ORIGINAL DISKS OF ZORRO II, EXCEPTED THE MENU DISK OF PULSION WHICH GIVEN BY MOODST OF ATARI LEGEND AND "
	dc.b	"THE ULTIMATE TINY SKWEEKS CRACKTRO WAS EXTRACTED FROM THE PROTECTED FLOPPY DISK GAME BY AYOROS OF 'IMPACT' HIMSELF! "
	dc.b	"                          "
	dc.b	"OUR ACTUALITY FOR THE NEXT YEAR IS VERY FULL! WE WILL PROVIDE A LOT OF FLOPPY GAME DISKS FOR ATARI LEGEND WITH "
	dc.b	"INTROS FROM US WHICH INVOLVED ATARI CREWS AS ELITE, FACTORY AND IMPACT.               "
	dc.b	"ANOTHER STUFFS LIKE FULL DEMOS DISKS OR SAMPLE DEMO DISKS CAME FROM I.F.A. (AN OLD FRENCH PUBLIC DOMAIN) ARRIVED SOON IN DEMOZOO! "
	dc.b	"AND PLEASE LOTEK! YOU SHOULD BE READY SOON TO MANAGE THE FLOW ,) "
	dc.b	"                          "
	dc.b	"OF COURSE ALL ORIGINAL EDUCATIONAL GAMES WE WILL SHARE SOON COME FROM SHREDDER'S CAVE (HORS-LA-LOI), AN OLD MEMBER OF ATARI LEGEND WHO PAST AWAY "
	dc.b	"AND LET HIS WIFE AND SON ALONE TODAY... AND GEORGE (SHADOW TEAM) WHO MISS US TOO! "
	dc.b	"                          "
	dc.b	"THIS YEAR NOEXTRA HAS BEEN PROUD TO CONTRIBUATE OF THE SPIRIT OF THE ERFURT ATARI ST MEGADEMO IN GERMANY AND THANKS ALL PEOPLE WHO PERMIT TO DID IT! "
	dc.b	"AND SLIPPY PLEASE, READ YOUR MESSAGE IN DISCORD ONE DAY BECAUSE YOU ARE NOT INCLUDED THE LAST VERSION OF OUR CHECKBOARD INTRO WITH THE LAST NYTRIK GFX INTRO MATE! "
	dc.b	"                          "
	dc.b	"LAST INFO: THE FRENCH TEAM HEMOROIDS COME BACK SOON WITH THE MEGADEMO CALL 'G.O.D.', THE INTRO PLUS THE MENU PLUS THE RESET DEMO SCREENS HAVE BEEN COMPLETED ONLY IN FULLSCREEN BY DYNO AND AYOROS :) "
	dc.b	"          HMD HOPE TO SEE ALL OLD AND NEW ATARI TEAMS TO RENEW WITH THE PAST AND GIVE AN ENTRY! "
	dc.b	"                          "
	dc.b	"                          LET'S WRAP AGAIN AND AGAIN...                   "
	dc.b	$0
	even

COURBES:even
	incbin	"COURBES.DAT"
ASCII:	even
	incbin	"ASCII.DAT"
CHARACTERS:	even
	incbin	"CHARS.DAT"

buffer_Circle:
	ds.b	160*126
	even