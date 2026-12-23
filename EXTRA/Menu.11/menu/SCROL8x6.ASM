**********************************
*   Scroll 8x6 font 1 bitplane   *
**********************************
* Original version ATOMUS/NOEX   *
**********************************
MPLAN equ 6-4                    *
MPOS equ 160*220                 *
**********************************
Init_mscroll:
	move.l	#mtexte,ptr_mtexte
	rts

Mscroll:
	move.w 	pas_car,d0
	cmp.w 	#8,d0
	bne.s 	plusloin
	clr.w 	pas_car
	move.l 	ptr_mtexte,a1
	move.b 	(a1),d0
	cmp.b 	#255,d0
	bne.s 	lsuite
	move.l 	#mtexte,ptr_mtexte
	move.l 	ptr_mtexte,a1
	move.b 	(a1),d0
lsuite:
	addq.l 	#1,ptr_mtexte
	asl.l 	#3,d0
	lea 	fonts,a1
	sub.w	#256,d0
	add.w 	d0,a1
	lea 	buffer_car,a2

i set 0
 rept 6
	move.b 	(a1)+,i(a2)	;	Caracter to Buffer
i set i+2
 endr

plusloin:
	addq.w 	#1,pas_car
	lea 	buffer_mscrol,a1	;	Display buffer + left scroll
	lea 	buffer_car,a2
i set 0
 rept 6
	roxl 	(a2)+
	roxl 	i+38(a1)
	roxl 	i+36(a1)
	roxl 	i+34(a1)
	roxl 	i+32(a1)
	roxl 	i+30(a1)
	roxl 	i+28(a1)
	roxl 	i+26(a1)
	roxl 	i+24(a1)
	roxl 	i+22(a1)
	roxl 	i+20(a1)
	roxl 	i+18(a1)
	roxl 	i+16(a1)
	roxl 	i+14(a1)
	roxl 	i+12(a1)
	roxl 	i+10(a1)
	roxl 	i+08(a1)
	roxl 	i+06(a1)
	roxl 	i+04(a1)
	roxl 	i+02(a1)
	roxl 	i+00(a1)
i set i+40
 endr

	movea.l 	Zorro_scr1,a1	;	buffer to screen
	add.l	#MPOS+MPLAN,a1
	lea 	buffer_mscrol,a2
i set 2
 rept 6	*	hauteur du scroll
	move.w 	(a2)+,i+002(a1)
	move.w 	(a2)+,i+010(a1)
	move.w 	(a2)+,i+018(a1)
	move.w 	(a2)+,i+026(a1)
	move.w 	(a2)+,i+034(a1)
	move.w 	(a2)+,i+042(a1)
	move.w 	(a2)+,i+050(a1)
	move.w 	(a2)+,i+058(a1)
	move.w 	(a2)+,i+066(a1)
	move.w 	(a2)+,i+074(a1)
	move.w 	(a2)+,i+082(a1)
	move.w 	(a2)+,i+090(a1)
	move.w 	(a2)+,i+098(a1)
	move.w 	(a2)+,i+106(a1)
	move.w 	(a2)+,i+114(a1)
	move.w 	(a2)+,i+122(a1)
	move.w 	(a2)+,i+130(a1)
	move.w 	(a2)+,i+138(a1)
	move.w 	(a2)+,i+146(a1)
	move.w 	(a2)+,i+154(a1)
i set 	i+160
 endr
	rts

mtexte:
* < !'#$%&"()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\]^_`abcdefghijklmnopqrstuvwxyzCUR> *
; Atomus
	dc.b "atomus and noextra is back in 2023 to release and perform a new extra compilation with a lot of goodies! "
	dc.b "this menu is coding by atomus there are a long time and it takes 2 mega of memories, if you haven't, "
	dc.b "you cannot see an old finish revision release from hmd in 2021 who need them all :-) "
	dc.b "graphisms and fonts by mister.a and a cool music from ad / mps (thank you very much adrien!) "
	dc.b "and as always, thanks to zorro 2 to release this production in 2023! atari for ever!"
	dc.b "                            "
; Stranger
	dc.b "stranger from the caribbean on the keyboard! as always, i'm delighted to be able to write some words "
	dc.b "in an hmd prod, especially as i've just celebrated my 50th birthday this week, and i'm happy to be part "
	dc.b "of this big family that is demoscene. i'd like to thank all the active members of the group for managing "
	dc.b "to find time to code, graph and compose on our fantastic machine. i'm also extremely pleased to announce "
	dc.b "that one of my long-standing projects is currently being printed, 400 pages of logos! ",$22,"demoscene - the logo "
	dc.b "art",$22,", the best christmas gift to order at www.editions64k.fr. big up to all my buddies in hmd, dlg crew and rebels."
	dc.b "                            "
; Zorro2
	dc.b "little words from zorro 2 about items. two little crappy intros from sir dbug ii not did in assembler, maybe we can "
	dc.b "have some issues between launched another intros in the menu but who don't care, the reset button is your best friend in this case. "
	dc.b "dma intro given by maartau who made a lot of intro for al, elite, tce like chess simulator cracktro. i redid the compil zik from "
	dc.b "furax, it's not the original! the gasp vote disk made in gfa basic that's why you need to launch it via the gem desktop, thanks axel! "
	dc.b "and finally hope that you enjoy another productions not really spread by hemoroids, the square v2's brutal loader with his "
	dc.b "hidden screen and a real compliance with last hardware and the univited intro release in 2022. it was about time to release it! "
	dc.b "and if you want to know who made it, don't read scrolltexts but ask me :))"
; -EOF-
	dc.b "                        let's wrap again.                        "
	dc.b	$ff
	even

ptr_mtexte:
	ds.l	1
pas_car:
	ds.w 	1
buffer_car:
	ds.w 	8
buffer_mscrol:
	ds.w	200
	even
