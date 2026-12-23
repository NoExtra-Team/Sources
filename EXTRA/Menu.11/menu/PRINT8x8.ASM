*********************************************************************
*                   TEXTE FONT 8x8 ONE BITPLANE                     *
*********************************************************************
CHARS      equ 40  ; chars per line, 80=for med res, 40 for low res *
LINES      equ 33  ; 33 for 8x8 font, 45 with 6x6 font              *
FONTSIZE   equ 6   ; 8=8x8, 6=6x6 font                              *
SHIFTSIZE  equ 4   ; 2=MED RESOLUTION, 4=LOW RESOLUTION             *
*********************************************************************
print_text:     clr.w   x_curs
                clr.l   x_offset
                clr.l   y_offset
                lea     message,a2
new_char:       bsr     _x_conversion
                moveq   #0,d0    
                move.b  (a2)+,d0	;if zero, stop routine
                cmp.b   #0,d0
                beq     LF
.test_plan_1:   cmpi.b  #$fd,d0 ; plan #0
                bne.s   .test_plan_2
                move.w  #0,pointeur_plan
                bra.s   new_char
                bra.s   .fin_de_ligne
.test_plan_2:   cmpi.b  #$fc,d0 ; plan #1
                bne.s   .fin_de_ligne
                move.w  #4,pointeur_plan
                bra.s   new_char
.fin_de_ligne:  cmpi.b  #$ff,d0
                bne.s   process_char
                rts

process_char:   asl.w   #3,d0                ; valeur * 8
                lea     fonts,a1
                sub.w   #256,d0
                adda.w  d0,a1
                
                movea.l Zorro_dest,a0
                lea     76*160+6(a0),a0
                adda.w  pointeur_plan,a0
                adda.l  y_offset,a0
                adda.l  x_offset,a0
                
                rept	FONTSIZE               ; Copy letter
                move.b  (a1)+,(a0)
                lea     160(a0),a0
                endr
                
                addq.w  #1,x_curs           
                cmpi.w  #CHARS,x_curs        ; 79 for MED res
                bls     new_char
                move.w  #CHARS,x_curs        ; 79 for MED res
                bra     new_char

LF:             clr.w   x_curs               ; back to first char
                addi.l  #FONTSIZE*160+160*4,y_offset ; linefeed when reached ',0'
                cmpi.l  #LINES*FONTSIZE*160,y_offset
                bls     new_char
                move.l  #LINES*FONTSIZE*160,y_offset
                bra     new_char

_x_conversion:  move.w  x_curs,d0
                and.l   #$ffff,d0
                btst    #0,d0
                beq.s   _even
                subq.w  #1,d0
                mulu    #SHIFTSIZE,d0        ; 2=med res, 4=low
                addq.w  #1,d0
                bra     _done_conv
_even:          mulu    #SHIFTSIZE,d0        ; 2=med res, 4=low
_done_conv:     move.l  d0,x_offset
                rts

message:
	dc.b	$fd ; en 1er plan
;      +                                       +
	dc.b "   NOEXTRA PRESENTS EXTRA VOLUME -XI-  ",0
	dc.b "   ----------------------------------  ",0
	dc.b "F1 T.T.Z.P./ARKANOID INTRO",0
	dc.b "F2 D.M.A/SPEEDBAL INTRO",0
	dc.b "F3 NOEXTRA/CHESS SIMULATOR'90 INTRO",0
	dc.b "F4 AN COOL/DOT DEMO",0
	dc.b "F5 EQUINOX-HEMOROIDS/FURAX CD MUSIC",0
	dc.b "F6 HEMOROIDS/GASP VOTE MENU DISK ",0
	dc.b "F7 DYNAMIC DUO/FILLED THREED VECTOR DEMO",0
	dc.b "F8 T.T.Z.P./DEGUG II INTRO",0
	dc.b "F9 HEMOROIDS/UNIVITED INTRO",0
	dc.b "SPACE HEMOROIDS/SQUARE V2 HEAVY LOADER",0
	dc.b $ff  
	even
fonts:
	incbin 	"FONTSMAL.DAT"
	even

x_curs:
	ds.l 1
y_offset:
	ds.l 1
x_offset:
	ds.l 1
pointeur_plan:
	ds.w 1
	even
