*********************************************************************
*                  TEXTE FONT 8*8 ONE - BITPLANE                    *
*********************************************************************
*                   ORIGINAL CODE BY AVENGER/AL                     *
*                   MODIFIED BY ZORRO 2/NOEXTRA                     *
*********************************************************************
CHARS      equ 40  ; chars per line, 80=for med res, 40 for low res *
LINES      equ 33  ; 33 for 8x8 font, 45 with 6x6 font              *
FONTSIZE   equ 8   ; 8=8x8, 6=6x6 font                              *
SHIFTSIZE  equ 4   ; 2=MED RESOLUTION, 4=LOW RESOLUTION             *
POSTLINES  equ 72*160+0 ; Position of the text in teh screen        *
*********************************************************************
print_text:     clr.w   x_curs
                clr.l   x_offset
                clr.l   y_offset
                lea     message,a2
new_char:       bsr     _x_conversion
                moveq   #0,d0    
                move.b  (a2)+,d0	           ; if zero, stop routine
                cmp.b   #0,d0
                beq     LF
.test_plan_1:   cmpi.b  #$fd,d0 ; plan #0
                bne.s   .test_plan_2
                move.w  #0,pointeur_plan
                bra.s   new_char
                bra.s   .fin_de_ligne
.test_plan_2:   cmpi.b  #$fc,d0 ; plan #1
                bne.s   .fin_de_ligne
                move.w  #0,pointeur_plan
                bra.s   new_char
.fin_de_ligne:  cmpi.b  #$ff,d0
                bne.s   process_char
                rts

process_char:   asl.w   #3,d0                ; valeur * 8
                lea     fonts,a1
                sub.w   #256,d0
                adda.w  d0,a1
                
                movea.l physique(pc),a0
                add.l	#POSTLINES,a0
                adda.w  pointeur_plan,a0
                adda.l  y_offset,a0
                adda.l  x_offset,a0
                
                movea.l physique+4(pc),a3
                add.l	#POSTLINES,a3
                adda.w  pointeur_plan,a3
                adda.l  y_offset,a3
                adda.l  x_offset,a3

                rept	FONTSIZE               ; Copy letter
                move.b  (a1),(a0)
                move.b  (a1)+,(a3)
                lea     160(a0),a0
                lea     160(a3),a3
                endr
                
                addq.w  #1,x_curs           
                cmpi.w  #CHARS,x_curs        ; 79 for MED res
                bls     new_char
                move.w  #CHARS,x_curs        ; 79 for MED res
                bra     new_char

LF:             clr.w   x_curs               ; back to first char
                addi.l  #FONTSIZE*160+160,y_offset ; linefeed when reached ',0'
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

message:	even
	DC.B      $fd ; en 1er plan
*           +                                       +
	DC.B      "        PRESENTS EXTRA MENU #12        ",0,0
	DC.B      "      F1:ALDEBO 0.12 - STARFIELD",0
	DC.B      "      F2:CB - LITTLE INTRO DCK",0
	DC.B      "      F3:EAGLES - MENU CD#16",0
	DC.B      "      F4:IMMORTALS - BIG ESPACE",0
	DC.B      "      F5:KIKSOFT - MJJPROD PLASMA",0
	DC.B      "      F6:PULSION - MENU CD#32",0
	DC.B      "      F7:TNPGA - DCK SAMPLER TIME",0
	DC.B      "      F8:TWILIGHT - SPEED POWER",0
	DC.B      "      F9:ULTIMATE - T.S. CRACKTRO",0
	DC.B      "      F10:VENGEUR - USE-IT CD#7",$ff
	even
fonts:	even
	incbin	"FONTREPS.DAT"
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