0000 280840b9                 ldr	w8, [x1, #8]
0004 3f01086b                 cmp	w9, w8
0008 40000054                 b.eq	#8
000c 6d4cfd17                 b	#-708172
0010 1f2003d5                 nop
0014 e95340d1                 sub	x9, sp, #20, lsl #12
0018 3f0100f9                 str	xzr, [x9]
001c ff4301d1                 sub	sp, sp, #80
0020 fd7b04a9                 stp	x29, x30, [sp, #64]
0024 e84d0018                 ldr	w8, #2492
0028 892340b9                 ldr	w9, [x28, #32]
002c 1f0109eb                 cmp	x8, x9
0030 e14c0054                 b.ne	#2460
0034 35900091                 add	x21, x1, #36
0038 aafedf88                 ldar	w10, [x21]
003c 4df17dd3                 lsl	x13, x10, #3
0040 ec0302aa                 mov	x12, x2
0044 ef0301aa                 mov	x15, x1
0048 2d3e00b4                 cbz	x13, #1988
004c 4a0840b9                 ldr	w10, [x2, #8]
0050 44055fd2                 eor	x4, x10, #0x600000000
0054 8b1040f9                 ldr	x11, [x4, #32]
0058 00ef8cd2                 mov	x0, #26488
005c 0020a0f2                 movk	x0, #256, lsl #16
0060 c000c0f2                 movk	x0, #6, lsl #32
0064 7f0100eb                 cmp	x11, x0
0068 810f0054                 b.ne	#496
006c 0b20a0d2                 mov	x11, #16777216
0070 0b708df2                 movk	x11, #27520
0074 5f010b6b                 cmp	w10, w11
0078 813d0054                 b.ne	#1968
007c fd030caa                 mov	x29, x12
0080 aa2540b9                 ldr	w10, [x13, #36]
0084 4e050011                 add	w14, w10, #1
0088 5f090031                 cmn	w10, #2
008c a0400054                 b.eq	#2068
0090 df110071                 cmp	w14, #4
0094 2a410054                 b.ge	#2084
0098 80df40f9                 ldr	x0, [x28, #440]
009c 8ae740f9                 ldr	x10, [x28, #456]
00a0 0bc00091                 add	x11, x0, #48
00a4 7f010aeb                 cmp	x11, x10
00a8 a2290054                 b.hs	#1332
00ac ea0340b2                 orr	x10, xzr, #0x1
00b0 8bdf00f9                 str	x11, [x28, #440]
00b4 0a0000f9                 str	x10, [x0]
00b8 0a20a0d2                 mov	x10, #16777216
00bc 0a558cf2                 movk	x10, #25256
00c0 706180f9                 prfm	pstl1keep, [x11, #192]
00c4 0a0800b9                 str	w10, [x0, #8]
00c8 0a400091                 add	x10, x0, #16
00cc 1f0c00b9                 str	wzr, [x0, #12]
00d0 5f7d00a9                 stp	xzr, xzr, [x10]
00d4 5f7d01a9                 stp	xzr, xzr, [x10, #16]
00d8 ef3300a9                 stp	x15, x12, [sp]
00dc ed0b00f9                 str	x13, [sp, #16]
00e0 f51300f9                 str	x21, [sp, #32]
00e4 bf3a03d5                 dmb	ishst
00e8 e00f00f9                 str	x0, [sp, #24]
00ec e10300aa                 mov	x1, x0
00f0 f44cfd97                 bl	#-707632
00f4 1f2003d5                 nop
00f8 9f6480f2                 movk	xzr, #804
00fc 1f0080f2                 movk	xzr, #0
0100 aa0f40b9                 ldr	w10, [x29, #12]
0104 41f17dd3                 lsl	x1, x10, #3
0108 013600b4                 cbz	x1, #1728
010c ed4cfd97                 bl	#-707660
0110 1f2003d5                 nop
0114 1f6880f2                 movk	xzr, #832
0118 1f2080f2                 movk	xzr, #256
011c 8b03c139                 ldrsb	w11, [x28, #64]
0120 f30300aa                 mov	x19, x0
0124 4b190035                 cbnz	w11, #808
0128 f40f40f9                 ldr	x20, [sp, #24]
012c ec0313aa                 mov	x12, x19
0130 eb0314aa                 mov	x11, x20
0134 ea030caa                 mov	x10, x12
0138 4a010bca                 eor	x10, x10, x11
013c 8dfd43d3                 lsr	x13, x12, #3
0140 4afd55d3                 lsr	x10, x10, #21
0144 f50b40f9                 ldr	x21, [sp, #16]
0148 b3fe43d3                 lsr	x19, x21, #3
014c 96fe43d3                 lsr	x22, x20, #3
0150 8d2a00b9                 str	w13, [x20, #40]
0154 4a0100b4                 cbz	x10, #40
0158 2c0100b4                 cbz	x12, #36
015c 6afd49d3                 lsr	x10, x11, #9
0160 0b0086d2                 mov	x11, #12288
0164 cb91bef2                 movk	x11, #62606, lsl #16
0168 abefdff2                 movk	x11, #65405, lsl #32
016c 60010a8b                 add	x0, x11, x10
0170 0b00c039                 ldrsb	w11, [x0]
0174 7f090071                 cmp	w11, #2
0178 611d0054                 b.ne	#940
017c 8a03c139                 ldrsb	w10, [x28, #64]
0180 ea170035                 cbnz	w10, #764
0184 ea0314aa                 mov	x10, x20
0188 eb0315aa                 mov	x11, x21
018c 6b010aca                 eor	x11, x11, x10
0190 6bfd55d3                 lsr	x11, x11, #21
0194 932e00b9                 str	w19, [x20, #44]
0198 2b0100b4                 cbz	x11, #36
019c 4afd49d3                 lsr	x10, x10, #9
01a0 0b0086d2                 mov	x11, #12288
01a4 cb91bef2                 movk	x11, #62606, lsl #16
01a8 abefdff2                 movk	x11, #65405, lsl #32
01ac 60010a8b                 add	x0, x11, x10
01b0 0a00c039                 ldrsb	w10, [x0]
01b4 5f090071                 cmp	w10, #2
01b8 81180054                 b.ne	#784
01bc ab2640b9                 ldr	w11, [x21, #36]
01c0 6a050011                 add	w10, w11, #1
01c4 8a2600b9                 str	w10, [x20, #36]
01c8 bf3b03d5                 dmb	ish
01cc 8b03c139                 ldrsb	w11, [x28, #64]
01d0 cb160035                 cbnz	w11, #728
01d4 f51340f9                 ldr	x21, [sp, #32]
01d8 e80313aa                 mov	x8, x19
01dc b6fee888                 casal	w8, w22, [x21]
01e0 1f01136b                 cmp	w8, w19
01e4 f3179f9a                 cset	x19, eq
01e8 d3010034                 cbz	w19, #56
01ec ea0315aa                 mov	x10, x21
01f0 eb0314aa                 mov	x11, x20
01f4 6b010aca                 eor	x11, x11, x10
01f8 6bfd55d3                 lsr	x11, x11, #21
01fc 2b0100b4                 cbz	x11, #36
0200 4afd49d3                 lsr	x10, x10, #9
0204 0b0086d2                 mov	x11, #12288
0208 cb91bef2                 movk	x11, #62606, lsl #16
020c abefdff2                 movk	x11, #65405, lsl #32
0210 60010a8b                 add	x0, x11, x10
0214 0b00c039                 ldrsb	w11, [x0]
0218 7f090071                 cmp	w11, #2
021c 211b0054                 b.ne	#868
0220 8a2f42f9                 ldr	x10, [x28, #1112]
0224 5f0140b9                 ldr	wzr, [x10]
0228 f3000034                 cbz	w19, #28
022c fd7b44a9                 ldp	x29, x30, [sp, #64]
0230 ff430191                 add	sp, sp, #80
0234 882b42f9                 ldr	x8, [x28, #1104]
0238 ff6328eb                 cmp	sp, x8
023c 283c0054                 b.hi	#1924
0240 c0035fd6                 ret
0244 abfedf88                 ldar	w11, [x21]
0248 6df17dd3                 lsl	x13, x11, #3
024c ed3400b4                 cbz	x13, #1692
0250 ef3340a9                 ldp	x15, x12, [sp]
0254 8bffff17                 b	#-468
0258 e50340b2                 orr	x5, xzr, #0x1
025c 895040f9                 ldr	x9, [x4, #160]
0260 805040fd                 ldr	d0, [x4, #160]
0264 8901c836                 tbz	w9, #25, #48
0268 0054665f                 shl	d0, d0, #38
026c 0058200e                 cnt	v0.8b, v0.8b
0270 00b8310e                 addv	b0, v0.8b
0274 0300669e                 fmov	x3, d0
0278 811440f9                 ldr	x1, [x4, #40]
027c 257863f8                 ldr	x5, [x1, x3, lsl #3]
0280 a50000ca                 eor	x5, x5, x0
0284 850000b4                 cbz	x5, #16
0288 6900d036                 tbz	w9, #26, #12
028c 2965c993                 ror	x9, x9, #25
0290 7873fd97                 bl	#-668192
0294 c5eeffb4                 cbz	x5, #-552
0298 0e00a0d2                 movz	x14, #0, lsl #16
029c 0e0f9df2                 movk	x14, #59512
02a0 5f010e6b                 cmp	w10, w14
02a4 212c0054                 b.ne	#1412
02a8 fd030caa                 mov	x29, x12
02ac b7ff43d3                 lsr	x23, x29, #3
02b0 aa2540b9                 ldr	w10, [x13, #36]
02b4 4e050011                 add	w14, w10, #1
02b8 5f090031                 cmn	w10, #2
02bc 202f0054                 b.eq	#1508
02c0 df110071                 cmp	w14, #4
02c4 2a360054                 b.ge	#1732
02c8 80df40f9                 ldr	x0, [x28, #440]
02cc 8ae740f9                 ldr	x10, [x28, #456]
02d0 0bc00091                 add	x11, x0, #48
02d4 7f010aeb                 cmp	x11, x10
02d8 02260054                 b.hs	#1216
02dc ea0340b2                 orr	x10, xzr, #0x1
02e0 8bdf00f9                 str	x11, [x28, #440]
02e4 0a0000f9                 str	x10, [x0]
02e8 0e20a0d2                 mov	x14, #16777216
02ec 0e558cf2                 movk	x14, #25256
02f0 706180f9                 prfm	pstl1keep, [x11, #192]
02f4 0e0800b9                 str	w14, [x0, #8]
02f8 0a400091                 add	x10, x0, #16
02fc 1f0c00b9                 str	wzr, [x0, #12]
0300 5f7d00a9                 stp	xzr, xzr, [x10]
0304 5f7d01a9                 stp	xzr, xzr, [x10, #16]
0308 ef3300a9                 stp	x15, x12, [sp]
030c ed0b00f9                 str	x13, [sp, #16]
0310 f51300f9                 str	x21, [sp, #32]
0314 f72b00b9                 str	w23, [sp, #40]
0318 bf3a03d5                 dmb	ishst
031c e00f00f9                 str	x0, [sp, #24]
0320 e10300aa                 mov	x1, x0
0324 674cfd97                 bl	#-708196
0328 1f2003d5                 nop
032c 1fab80f2                 movk	xzr, #1368
0330 1f6080f2                 movk	xzr, #768
0334 8b03c139                 ldrsb	w11, [x28, #64]
0338 8b160035                 cbnz	w11, #720
033c f60f40f9                 ldr	x22, [sp, #24]
0340 ea0316aa                 mov	x10, x22
0344 eb031daa                 mov	x11, x29
0348 6b010aca                 eor	x11, x11, x10
034c 6bfd55d3                 lsr	x11, x11, #21
0350 f50b40f9                 ldr	x21, [sp, #16]
0354 b4fe43d3                 lsr	x20, x21, #3
0358 d3fe43d3                 lsr	x19, x22, #3
035c f72b40b9                 ldr	w23, [sp, #40]
0360 d72a00b9                 str	w23, [x22, #40]
0364 2b0100b4                 cbz	x11, #36
0368 4afd49d3                 lsr	x10, x10, #9
036c 0b0086d2                 mov	x11, #12288
0370 cb91bef2                 movk	x11, #62606, lsl #16
0374 abefdff2                 movk	x11, #65405, lsl #32
0378 60010a8b                 add	x0, x11, x10
037c 0b00c039                 ldrsb	w11, [x0]
0380 7f090071                 cmp	w11, #2
0384 01180054                 b.ne	#768
0388 8a03c139                 ldrsb	w10, [x28, #64]
038c 6a150035                 cbnz	w10, #684
0390 ea0316aa                 mov	x10, x22
0394 eb0315aa                 mov	x11, x21
0398 6b010aca                 eor	x11, x11, x10
039c 6bfd55d3                 lsr	x11, x11, #21
03a0 d42e00b9                 str	w20, [x22, #44]
03a4 2b0100b4                 cbz	x11, #36
03a8 4afd49d3                 lsr	x10, x10, #9
03ac 0b0086d2                 mov	x11, #12288
03b0 cb91bef2                 movk	x11, #62606, lsl #16
03b4 abefdff2                 movk	x11, #65405, lsl #32
03b8 60010a8b                 add	x0, x11, x10
03bc 0a00c039                 ldrsb	w10, [x0]
03c0 5f090071                 cmp	w10, #2
03c4 e1180054                 b.ne	#796
03c8 ab2640b9                 ldr	w11, [x21, #36]
03cc 6a050011                 add	w10, w11, #1
03d0 ca2600b9                 str	w10, [x22, #36]
03d4 bf3b03d5                 dmb	ish
03d8 8b03c139                 ldrsb	w11, [x28, #64]
03dc 4b140035                 cbnz	w11, #648
03e0 f51340f9                 ldr	x21, [sp, #32]
03e4 e80314aa                 mov	x8, x20
03e8 b3fee888                 casal	w8, w19, [x21]
03ec 1f01146b                 cmp	w8, w20
03f0 f3179f9a                 cset	x19, eq
03f4 d3010034                 cbz	w19, #56
03f8 ea0315aa                 mov	x10, x21
03fc eb0316aa                 mov	x11, x22
0400 6b010aca                 eor	x11, x11, x10
0404 6bfd55d3                 lsr	x11, x11, #21
0408 2b0100b4                 cbz	x11, #36
040c 4afd49d3                 lsr	x10, x10, #9
0410 0b0086d2                 mov	x11, #12288
0414 cb91bef2                 movk	x11, #62606, lsl #16
0418 abefdff2                 movk	x11, #65405, lsl #32
041c 60010a8b                 add	x0, x11, x10
0420 0b00c039                 ldrsb	w11, [x0]
0424 7f090071                 cmp	w11, #2
0428 a1180054                 b.ne	#788
042c 8a2f42f9                 ldr	x10, [x28, #1112]
0430 5f0140b9                 ldr	wzr, [x10]
0434 d3efff35                 cbnz	w19, #-520
0438 abfedf88                 ldar	w11, [x21]
043c 6df17dd3                 lsl	x13, x11, #3
0440 4d2500b4                 cbz	x13, #1192
0444 ef3340a9                 ldp	x15, x12, [sp]
0448 9affff17                 b	#-408
044c f40f40f9                 ldr	x20, [sp, #24]
0450 8a2a40b9                 ldr	w10, [x20, #40]
0454 40f17dd3                 lsl	x0, x10, #3
0458 a0e6ffb4                 cbz	x0, #-812
045c 8a1740f9                 ldr	x10, [x28, #40]
0460 4a1f00b4                 cbz	x10, #1000
0464 8b1f40f9                 ldr	x11, [x28, #56]
0468 4c2100d1                 sub	x12, x10, #8
046c 6a010a8b                 add	x10, x11, x10
0470 40811ff8                 stur	x0, [x10, #-8]
0474 8c1700f9                 str	x12, [x28, #40]
0478 2dffff17                 b	#-844
047c 8b2e40b9                 ldr	w11, [x20, #44]
0480 60f17dd3                 lsl	x0, x11, #3
0484 00e8ffb4                 cbz	x0, #-768
0488 8a1740f9                 ldr	x10, [x28, #40]
048c 4a1f00b4                 cbz	x10, #1000
0490 8b1f40f9                 ldr	x11, [x28, #56]
0494 4c2100d1                 sub	x12, x10, #8
0498 6a010a8b                 add	x10, x11, x10
049c 40811ff8                 stur	x0, [x10, #-8]
04a0 8c1700f9                 str	x12, [x28, #40]
04a4 38ffff17                 b	#-800
04a8 8a1740f9                 ldr	x10, [x28, #40]
04ac 8a1900b4                 cbz	x10, #816
04b0 8b1f40f9                 ldr	x11, [x28, #56]
04b4 4c2100d1                 sub	x12, x10, #8
04b8 6a010a8b                 add	x10, x11, x10
04bc 55811ff8                 stur	x21, [x10, #-8]
04c0 8c1700f9                 str	x12, [x28, #40]
04c4 44ffff17                 b	#-752
04c8 8a2740f9                 ldr	x10, [x28, #72]
04cc 8b2f40f9                 ldr	x11, [x28, #88]
04d0 bf3b03d5                 dmb	ish
04d4 0c00c039                 ldrsb	w12, [x0]
04d8 2ce7ff34                 cbz	w12, #-796
04dc 1f000039                 strb	wzr, [x0]
04e0 8a0100b5                 cbnz	x10, #48
04e4 e1031caa                 mov	x1, x28
04e8 c9000010                 adr	x9, #24
04ec 89d701f9                 str	x9, [x28, #936]
04f0 08aa9cd2                 mov	x8, #58704
04f4 a83ebff2                 movk	x8, #63989, lsl #16
04f8 a8efdff2                 movk	x8, #65405, lsl #32
04fc 00013fd6                 blr	x8
0500 1f2003d5                 nop
0504 1f0080f2                 movk	xzr, #0
0508 1f0080f2                 movk	xzr, #0
050c 2cffff17                 b	#-848
0510 4c2100d1                 sub	x12, x10, #8
0514 6a010a8b                 add	x10, x11, x10
0518 40811ff8                 stur	x0, [x10, #-8]
051c 8c2700f9                 str	x12, [x28, #72]
0520 27ffff17                 b	#-868
0524 8a2f40f9                 ldr	x10, [x28, #88]
0528 8b2740f9                 ldr	x11, [x28, #72]
052c bf3b03d5                 dmb	ish
0530 0d00c039                 ldrsb	w13, [x0]
0534 4de2ff34                 cbz	w13, #-952
0538 1f000039                 strb	wzr, [x0]
053c 8b0100b5                 cbnz	x11, #48
0540 e1031caa                 mov	x1, x28
0544 c9000010                 adr	x9, #24
0548 89d701f9                 str	x9, [x28, #936]
054c 08aa9cd2                 mov	x8, #58704
0550 a83ebff2                 movk	x8, #63989, lsl #16
0554 a8efdff2                 movk	x8, #65405, lsl #32
0558 00013fd6                 blr	x8
055c 1f2003d5                 nop
0560 1f0080f2                 movk	xzr, #0
0564 1f0080f2                 movk	xzr, #0
0568 05ffff17                 b	#-1004
056c 6c2100d1                 sub	x12, x11, #8
0570 4a010b8b                 add	x10, x10, x11
0574 40811ff8                 stur	x0, [x10, #-8]
0578 8c2700f9                 str	x12, [x28, #72]
057c 00ffff17                 b	#-1024
0580 8a2740f9                 ldr	x10, [x28, #72]
0584 8b2f40f9                 ldr	x11, [x28, #88]
0588 bf3b03d5                 dmb	ish
058c 0d00c039                 ldrsb	w13, [x0]
0590 8de4ff34                 cbz	w13, #-880
0594 1f000039                 strb	wzr, [x0]
0598 8a0100b5                 cbnz	x10, #48
059c e1031caa                 mov	x1, x28
05a0 c9000010                 adr	x9, #24
05a4 89d701f9                 str	x9, [x28, #936]
05a8 08aa9cd2                 mov	x8, #58704
05ac a83ebff2                 movk	x8, #63989, lsl #16
05b0 a8efdff2                 movk	x8, #65405, lsl #32
05b4 00013fd6                 blr	x8
05b8 1f2003d5                 nop
05bc 1f0080f2                 movk	xzr, #0
05c0 1f0080f2                 movk	xzr, #0
05c4 17ffff17                 b	#-932
05c8 4c2100d1                 sub	x12, x10, #8
05cc 6a010a8b                 add	x10, x11, x10
05d0 40811ff8                 stur	x0, [x10, #-8]
05d4 8c2700f9                 str	x12, [x28, #72]
05d8 12ffff17                 b	#-952
05dc ef3300a9                 stp	x15, x12, [sp]
05e0 ed0b00f9                 str	x13, [sp, #16]
05e4 f51300f9                 str	x21, [sp, #32]
05e8 01558cd2                 mov	x1, #25256
05ec 0120a0f2                 movk	x1, #256, lsl #16
05f0 c100c0f2                 movk	x1, #6, lsl #32
05f4 d397fe97                 bl	#-368820
05f8 1f2003d5                 nop
05fc 1f0581f2                 movk	xzr, #2088
0600 1fa080f2                 movk	xzr, #1280
0604 b8feff17                 b	#-1312
0608 f60f40f9                 ldr	x22, [sp, #24]
060c ca2a40b9                 ldr	w10, [x22, #40]
0610 40f17dd3                 lsl	x0, x10, #3
0614 60e9ffb4                 cbz	x0, #-724
0618 8a1740f9                 ldr	x10, [x28, #40]
061c aa1800b4                 cbz	x10, #788
0620 8b1f40f9                 ldr	x11, [x28, #56]
0624 4c2100d1                 sub	x12, x10, #8
0628 6a010a8b                 add	x10, x11, x10
062c 40811ff8                 stur	x0, [x10, #-8]
0630 8c1700f9                 str	x12, [x28, #40]
0634 43ffff17                 b	#-756
0638 cb2e40b9                 ldr	w11, [x22, #44]
063c 60f17dd3                 lsl	x0, x11, #3
0640 80eaffb4                 cbz	x0, #-688
0644 8a1740f9                 ldr	x10, [x28, #40]
0648 aa1800b4                 cbz	x10, #788
064c 8b1f40f9                 ldr	x11, [x28, #56]
0650 4c2100d1                 sub	x12, x10, #8
0654 6a010a8b                 add	x10, x11, x10
0658 40811ff8                 stur	x0, [x10, #-8]
065c 8c1700f9                 str	x12, [x28, #40]
0660 4cffff17                 b	#-720
0664 8a1740f9                 ldr	x10, [x28, #40]
0668 ca1400b4                 cbz	x10, #664
066c 8b1f40f9                 ldr	x11, [x28, #56]
0670 4c2100d1                 sub	x12, x10, #8
0674 6a010a8b                 add	x10, x11, x10
0678 55811ff8                 stur	x21, [x10, #-8]
067c 8c1700f9                 str	x12, [x28, #40]
0680 58ffff17                 b	#-672
0684 8a2740f9                 ldr	x10, [x28, #72]
0688 8b2f40f9                 ldr	x11, [x28, #88]
068c bf3b03d5                 dmb	ish
0690 0d00c039                 ldrsb	w13, [x0]
0694 ade7ff34                 cbz	w13, #-780
0698 1f000039                 strb	wzr, [x0]
069c 8a0100b5                 cbnz	x10, #48
06a0 e1031caa                 mov	x1, x28
06a4 c9000010                 adr	x9, #24
06a8 89d701f9                 str	x9, [x28, #936]
06ac 08aa9cd2                 mov	x8, #58704
06b0 a83ebff2                 movk	x8, #63989, lsl #16
06b4 a8efdff2                 movk	x8, #65405, lsl #32
06b8 00013fd6                 blr	x8
06bc 1f2003d5                 nop
06c0 1f0080f2                 movk	xzr, #0
06c4 1f0080f2                 movk	xzr, #0
06c8 30ffff17                 b	#-832
06cc 4c2100d1                 sub	x12, x10, #8
06d0 6a010a8b                 add	x10, x11, x10
06d4 40811ff8                 stur	x0, [x10, #-8]
06d8 8c2700f9                 str	x12, [x28, #72]
06dc 2bffff17                 b	#-852
06e0 8a2740f9                 ldr	x10, [x28, #72]
06e4 8b2f40f9                 ldr	x11, [x28, #88]
06e8 bf3b03d5                 dmb	ish
06ec 0c00c039                 ldrsb	w12, [x0]
06f0 cce6ff34                 cbz	w12, #-808
06f4 1f000039                 strb	wzr, [x0]
06f8 8a0100b5                 cbnz	x10, #48
06fc e1031caa                 mov	x1, x28
0700 c9000010                 adr	x9, #24
0704 89d701f9                 str	x9, [x28, #936]
0708 08aa9cd2                 mov	x8, #58704
070c a83ebff2                 movk	x8, #63989, lsl #16
0710 a8efdff2                 movk	x8, #65405, lsl #32
0714 00013fd6                 blr	x8
0718 1f2003d5                 nop
071c 1f0080f2                 movk	xzr, #0
0720 1f0080f2                 movk	xzr, #0
0724 29ffff17                 b	#-860
0728 4c2100d1                 sub	x12, x10, #8
072c 6a010a8b                 add	x10, x11, x10
0730 40811ff8                 stur	x0, [x10, #-8]
0734 8c2700f9                 str	x12, [x28, #72]
0738 24ffff17                 b	#-880
073c 8a2740f9                 ldr	x10, [x28, #72]
0740 8b2f40f9                 ldr	x11, [x28, #88]
0744 bf3b03d5                 dmb	ish
0748 0d00c039                 ldrsb	w13, [x0]
074c 0de7ff34                 cbz	w13, #-800
0750 1f000039                 strb	wzr, [x0]
0754 8a0100b5                 cbnz	x10, #48
0758 e1031caa                 mov	x1, x28
075c c9000010                 adr	x9, #24
0760 89d701f9                 str	x9, [x28, #936]
0764 08aa9cd2                 mov	x8, #58704
0768 a83ebff2                 movk	x8, #63989, lsl #16
076c a8efdff2                 movk	x8, #65405, lsl #32
0770 00013fd6                 blr	x8
0774 1f2003d5                 nop
0778 1f0080f2                 movk	xzr, #0
077c 1f0080f2                 movk	xzr, #0
0780 2bffff17                 b	#-852
0784 4c2100d1                 sub	x12, x10, #8
0788 6a010a8b                 add	x10, x11, x10
078c 40811ff8                 stur	x0, [x10, #-8]
0790 8c2700f9                 str	x12, [x28, #72]
0794 26ffff17                 b	#-872
0798 ef3300a9                 stp	x15, x12, [sp]
079c ed0b00f9                 str	x13, [sp, #16]
07a0 f51300f9                 str	x21, [sp, #32]
07a4 f72b00b9                 str	w23, [sp, #40]
07a8 01558cd2                 mov	x1, #25256
07ac 0120a0f2                 movk	x1, #256, lsl #16
07b0 c100c0f2                 movk	x1, #6, lsl #32
07b4 6397fe97                 bl	#-369268
07b8 1f2003d5                 nop
07bc 1f3d81f2                 movk	xzr, #2536
07c0 1fc080f2                 movk	xzr, #1536
07c4 d5feff17                 b	#-1196
07c8 21018012                 mov	w1, #-10
07cc fd66fd97                 bl	#-680972
07d0 1f2003d5                 nop
07d4 1f4081f2                 movk	xzr, #2560
07d8 1fe080f2                 movk	xzr, #1792
07dc e1031caa                 mov	x1, x28
07e0 e00b40f9                 ldr	x0, [sp, #16]
07e4 c9000010                 adr	x9, #24
07e8 89d701f9                 str	x9, [x28, #936]
07ec 08a69cd2                 mov	x8, #58672
07f0 a83ebff2                 movk	x8, #63989, lsl #16
07f4 a8efdff2                 movk	x8, #65405, lsl #32
07f8 00013fd6                 blr	x8
07fc 1f2003d5                 nop
0800 1f0080f2                 movk	xzr, #0
0804 1f0080f2                 movk	xzr, #0
0808 73feff17                 b	#-1588
080c 61148012                 mov	w1, #-164
0810 fd030faa                 mov	x29, x15
0814 e20300f9                 str	x2, [sp]
0818 ea66fd97                 bl	#-681048
081c 1f2003d5                 nop
0820 9f4981f2                 movk	xzr, #2636
0824 1f0081f2                 movk	xzr, #2048
0828 21118012                 mov	w1, #-138
082c fd030faa                 mov	x29, x15
0830 ec0300f9                 str	x12, [sp]
0834 ed3701a9                 stp	x13, x13, [sp, #16]
0838 e266fd97                 bl	#-681080
083c 1f2003d5                 nop
0840 9f4d81f2                 movk	xzr, #2668
0844 1f2081f2                 movk	xzr, #2304
0848 e1031caa                 mov	x1, x28
084c c9000010                 adr	x9, #24
0850 89d701f9                 str	x9, [x28, #936]
0854 08a69cd2                 mov	x8, #58672
0858 a83ebff2                 movk	x8, #63989, lsl #16
085c a8efdff2                 movk	x8, #65405, lsl #32
0860 00013fd6                 blr	x8
0864 1f2003d5                 nop
0868 1f0080f2                 movk	xzr, #0
086c 1f0080f2                 movk	xzr, #0
0870 2ffeff17                 b	#-1860
0874 e1031caa                 mov	x1, x28
0878 c9000010                 adr	x9, #24
087c 89d701f9                 str	x9, [x28, #936]
0880 08a69cd2                 mov	x8, #58672
0884 a83ebff2                 movk	x8, #63989, lsl #16
0888 a8efdff2                 movk	x8, #65405, lsl #32
088c 00013fd6                 blr	x8
0890 1f2003d5                 nop
0894 1f0080f2                 movk	xzr, #0
0898 1f0080f2                 movk	xzr, #0
089c 3afeff17                 b	#-1816
08a0 41178012                 mov	w1, #-187
08a4 fd030a2a                 mov	w29, w10
08a8 c666fd97                 bl	#-681192
08ac 1f2003d5                 nop
08b0 9f5b81f2                 movk	xzr, #2780
08b4 1f4081f2                 movk	xzr, #2560
08b8 eb030caa                 mov	x11, x12
08bc ea030faa                 mov	x10, x15
08c0 ec030daa                 mov	x12, x13
08c4 41178012                 mov	w1, #-187
08c8 fd030aaa                 mov	x29, x10
08cc eb0300f9                 str	x11, [sp]
08d0 ec0b00f9                 str	x12, [sp, #16]
08d4 ee1f00b9                 str	w14, [sp, #28]
08d8 ba66fd97                 bl	#-681240
08dc 1f2003d5                 nop
08e0 9f6181f2                 movk	xzr, #2828
08e4 1f6081f2                 movk	xzr, #2816
08e8 61148012                 mov	w1, #-164
08ec fd0340f9                 ldr	x29, [sp]
08f0 b466fd97                 bl	#-681264
08f4 1f2003d5                 nop
08f8 9f6481f2                 movk	xzr, #2852
08fc 1f8081f2                 movk	xzr, #3072
0900 e1031caa                 mov	x1, x28
0904 e00b40f9                 ldr	x0, [sp, #16]
0908 c9000010                 adr	x9, #24
090c 89d701f9                 str	x9, [x28, #936]
0910 08a69cd2                 mov	x8, #58672
0914 a83ebff2                 movk	x8, #63989, lsl #16
0918 a8efdff2                 movk	x8, #65405, lsl #32
091c 00013fd6                 blr	x8
0920 1f2003d5                 nop
0924 1f0080f2                 movk	xzr, #0
0928 1f0080f2                 movk	xzr, #0
092c adfeff17                 b	#-1356
0930 e1031caa                 mov	x1, x28
0934 c9000010                 adr	x9, #24
0938 89d701f9                 str	x9, [x28, #936]
093c 08a69cd2                 mov	x8, #58672
0940 a83ebff2                 movk	x8, #63989, lsl #16
0944 a8efdff2                 movk	x8, #65405, lsl #32
0948 00013fd6                 blr	x8
094c 1f2003d5                 nop
0950 1f0080f2                 movk	xzr, #0
0954 1f0080f2                 movk	xzr, #0
0958 7afeff17                 b	#-1560
095c e1031caa                 mov	x1, x28
0960 c9000010                 adr	x9, #24
0964 89d701f9                 str	x9, [x28, #936]
0968 08a69cd2                 mov	x8, #58672
096c a83ebff2                 movk	x8, #63989, lsl #16
0970 a8efdff2                 movk	x8, #65405, lsl #32
0974 00013fd6                 blr	x8
0978 1f2003d5                 nop
097c 1f0080f2                 movk	xzr, #0
0980 1f0080f2                 movk	xzr, #0
0984 83feff17                 b	#-1524
0988 eb030caa                 mov	x11, x12
098c ea030faa                 mov	x10, x15
0990 ec030daa                 mov	x12, x13
0994 ccffff17                 b	#-208
0998 01000014                 b	#4
099c e10300aa                 mov	x1, x0
09a0 05000014                 b	#20
09a4 01000014                 b	#4
09a8 e10300aa                 mov	x1, x0
09ac 02000014                 b	#8
09b0 e10300aa                 mov	x1, x0
09b4 fd7b44a9                 ldp	x29, x30, [sp, #64]
09b8 ff430191                 add	sp, sp, #80
09bc 61adfe17                 b	#-346748
09c0 a8c3ff10                 adr	x8, #-1932
09c4 883702f9                 str	x8, [x28, #1128]
09c8 9e64fd17                 b	#-683400
09cc 08108bd2                 mov	x8, #22656
09d0 880cbdf2                 movk	x8, #59492, lsl #16
09d4 a8efdff2                 movk	x8, #65405, lsl #32
09d8 00013fd6                 blr	x8
09dc 96fdff17                 b	#-2472
09e0 00000000                 udf	#0
09e4 00000000                 udf	#0
