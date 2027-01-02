0000 280840b9                 ldr	w8, [x1, #8]
0004 3f01086b                 cmp	w9, w8
0008 c0010054                 b.eq	#56
000c 3d6dfb17                 b	#-1198860
0010 1f2003d5                 nop
0014 1f2003d5                 nop
0018 1f2003d5                 nop
001c 1f2003d5                 nop
0020 1f2003d5                 nop
0024 1f2003d5                 nop
0028 1f2003d5                 nop
002c 1f2003d5                 nop
0030 1f2003d5                 nop
0034 1f2003d5                 nop
0038 1f2003d5                 nop
003c 1f2003d5                 nop
0040 1f2003d5                 nop
0044 e95340d1                 sub	x9, sp, #20, lsl #12
0048 3f0100f9                 str	xzr, [x9]
004c ff0304d1                 sub	sp, sp, #256
0050 fd7b0fa9                 stp	x29, x30, [sp, #240]
0054 28010018                 ldr	w8, #36
0058 892340b9                 ldr	w9, [x28, #32]
005c 1f0109eb                 cmp	x8, x9
0060 e0000054                 b.eq	#28
0064 08108bd2                 mov	x8, #22656
0068 888cb0f2                 movk	x8, #33892, lsl #16
006c e8efdff2                 movk	x8, #65407, lsl #32
0070 00013fd6                 blr	x8
0074 02000014                 b	#8
0078 00000000                 udf	#0
007c e14b00f9                 str	x1, [sp, #144]
0080 e25300f9                 str	x2, [sp, #160]
0084 e0031faa                 mov	x0, xzr
0088 e04f00f9                 str	x0, [sp, #152]
008c 410100b4                 cbz	x1, #40
0090 05008cd2                 mov	x5, #24576
0094 0520a0f2                 movk	x5, #256, lsl #16
0098 0501c0f2                 movk	x5, #8, lsl #32
009c 260840b9                 ldr	w6, [x1, #8]
00a0 c6005dd2                 eor	x6, x6, #0x800000000
00a4 c82440f9                 ldr	x8, [x6, #72]
00a8 bf0008eb                 cmp	x5, x8
00ac 41000054                 b.ne	#8
00b0 03000014                 b	#12
00b4 e3031faa                 mov	x3, xzr
00b8 02000014                 b	#8
00bc e30340b2                 orr	x3, xzr, #0x1
00c0 7f000071                 cmp	w3, #0
00c4 61010054                 b.ne	#44
00c8 039a91d2                 mov	x3, #36048
00cc 23c8a2f2                 movk	x3, #5697, lsl #16
00d0 e300c0f2                 movk	x3, #7, lsl #32
00d4 e20301aa                 mov	x2, x1
00d8 e10303aa                 mov	x1, x3
00dc c96dfb97                 bl	#-1198300
00e0 1f2003d5                 nop
00e4 1f6a80f2                 movk	xzr, #848
00e8 1f0080f2                 movk	xzr, #0
00ec e14b40f9                 ldr	x1, [sp, #144]
00f0 820480d2                 mov	x2, #36
00f4 206862b8                 ldr	w0, [x1, x2]
00f8 00f07dd3                 lsl	x0, x0, #3
00fc bf3903d5                 dmb	ishld
0100 e30301aa                 mov	x3, x1
0104 e4077eb2                 orr	x4, xzr, #0xc
0108 5f0004eb                 cmp	x2, x4
010c e1000054                 b.ne	#28
0110 e8031faa                 mov	x8, xzr
0114 7f0008eb                 cmp	x3, x8
0118 80000054                 b.eq	#16
011c 82034139                 ldrb	w2, [x28, #64]
0120 5f000071                 cmp	w2, #0
0124 612e0054                 b.ne	#1484
0128 400100b4                 cbz	x0, #40
012c 03558cd2                 mov	x3, #25256
0130 0320a0f2                 movk	x3, #256, lsl #16
0134 0301c0f2                 movk	x3, #8, lsl #32
0138 040840b9                 ldr	w4, [x0, #8]
013c 84005dd2                 eor	x4, x4, #0x800000000
0140 882040f9                 ldr	x8, [x4, #64]
0144 7f0008eb                 cmp	x3, x8
0148 c12d0054                 b.ne	#1464
014c 01000014                 b	#4
0150 e05700f9                 str	x0, [sp, #168]
0154 e2031faa                 mov	x2, xzr
0158 1f0002eb                 cmp	x0, x2
015c a0280054                 b.eq	#1300
0160 022440b9                 ldr	w2, [x0, #36]
0164 5f080031                 cmn	w2, #2
0168 40280054                 b.eq	#1288
016c 42040011                 add	w2, w2, #1
0170 5f100071                 cmp	w2, #4
0174 ab040054                 b.lt	#148
0178 42100051                 sub	w2, w2, #4
017c e10302aa                 mov	x1, x2
0180 e20f1f32                 orr	w2, wzr, #0x1e
0184 1f6ffb97                 bl	#-1196932
0188 1f2003d5                 nop
018c 1f7f80f2                 movk	xzr, #1016
0190 1f2080f2                 movk	xzr, #256
0194 e0b300b9                 str	w0, [sp, #176]
0198 1a6ffb97                 bl	#-1196952
019c 1f2003d5                 nop
01a0 9f8180f2                 movk	xzr, #1036
01a4 1f4080f2                 movk	xzr, #512
01a8 e2030032                 orr	w2, wzr, #0x1
01ac e1b340b9                 ldr	w1, [sp, #176]
01b0 21100012                 and	w1, w1, #0x1f
01b4 4220c11a                 lsl	w2, w2, w1
01b8 e10300aa                 mov	x1, x0
01bc e9ff9fd2                 mov	x9, #65535
01c0 e9ffbff2                 movk	x9, #65535, lsl #16
01c4 e9ffdff2                 movk	x9, #65535, lsl #32
01c8 4e6efb97                 bl	#-1197768
01cc 1f2003d5                 nop
01d0 9f8780f2                 movk	xzr, #1084
01d4 1f6080f2                 movk	xzr, #768
01d8 1f000071                 cmp	w0, #0
01dc e3079f9a                 cset	x3, ne
01e0 1f000071                 cmp	w0, #0
01e4 e05740f9                 ldr	x0, [sp, #168]
01e8 61000054                 b.ne	#12
01ec e55740f9                 ldr	x5, [sp, #168]
01f0 09000014                 b	#36
01f4 042c40b9                 ldr	w4, [x0, #44]
01f8 84f07dd3                 lsl	x4, x4, #3
01fc e50300aa                 mov	x5, x0
0200 e00304aa                 mov	x0, x4
0204 04000014                 b	#16
0208 e50300aa                 mov	x5, x0
020c e00305aa                 mov	x0, x5
0210 0300a052                 movz	w3, #0, lsl #16
0214 e24f40f9                 ldr	x2, [sp, #152]
0218 e4031faa                 mov	x4, xzr
021c 5f0004eb                 cmp	x2, x4
0220 c1070054                 b.ne	#248
0224 e25340f9                 ldr	x2, [sp, #160]
0228 e4031faa                 mov	x4, xzr
022c 5f0004eb                 cmp	x2, x4
0230 e3b700b9                 str	w3, [sp, #180]
0234 c0030054                 b.eq	#120
0238 03558cd2                 mov	x3, #25256
023c 0320a0f2                 movk	x3, #256, lsl #16
0240 0301c0f2                 movk	x3, #8, lsl #32
0244 e70300aa                 mov	x7, x0
0248 80df40f9                 ldr	x0, [x28, #440]
024c 0bc00091                 add	x11, x0, #48
0250 88e740f9                 ldr	x8, [x28, #456]
0254 7f0108eb                 cmp	x11, x8
0258 a8250054                 b.hi	#1204
025c 8bdf00f9                 str	x11, [x28, #440]
0260 ea0340b2                 orr	x10, xzr, #0x1
0264 0a0000f9                 str	x10, [x0]
0268 6a005dd2                 eor	x10, x3, #0x800000000
026c 0a7c0129                 stp	w10, wzr, [x0, #8]
0270 0a400091                 add	x10, x0, #16
0274 5f7d00a9                 stp	xzr, xzr, [x10]
0278 5f7d01a9                 stp	xzr, xzr, [x10, #16]
027c bf3a03d5                 dmb	ishst
0280 e40302aa                 mov	x4, x2
0284 e20307aa                 mov	x2, x7
0288 e30304aa                 mov	x3, x4
028c e10300aa                 mov	x1, x0
0290 e05f00f9                 str	x0, [sp, #184]
0294 5b6dfb97                 bl	#-1198740
0298 1f2003d5                 nop
029c 1fa180f2                 movk	xzr, #1288
02a0 1f8080f2                 movk	xzr, #1024
02a4 e05f40f9                 ldr	x0, [sp, #184]
02a8 7f000014                 b	#508
02ac e70300aa                 mov	x7, x0
02b0 03558cd2                 mov	x3, #25256
02b4 0320a0f2                 movk	x3, #256, lsl #16
02b8 0301c0f2                 movk	x3, #8, lsl #32
02bc 80df40f9                 ldr	x0, [x28, #440]
02c0 0bc00091                 add	x11, x0, #48
02c4 88e740f9                 ldr	x8, [x28, #456]
02c8 7f0108eb                 cmp	x11, x8
02cc 48220054                 b.hi	#1096
02d0 8bdf00f9                 str	x11, [x28, #440]
02d4 ea0340b2                 orr	x10, xzr, #0x1
02d8 0a0000f9                 str	x10, [x0]
02dc 6a005dd2                 eor	x10, x3, #0x800000000
02e0 0a7c0129                 stp	w10, wzr, [x0, #8]
02e4 0a400091                 add	x10, x0, #16
02e8 5f7d00a9                 stp	xzr, xzr, [x10]
02ec 5f7d01a9                 stp	xzr, xzr, [x10, #16]
02f0 bf3a03d5                 dmb	ishst
02f4 e20307aa                 mov	x2, x7
02f8 e10300aa                 mov	x1, x0
02fc e06300f9                 str	x0, [sp, #192]
0300 406dfb97                 bl	#-1198848
0304 1f2003d5                 nop
0308 9fae80f2                 movk	xzr, #1396
030c 1fa080f2                 movk	xzr, #1280
0310 e06340f9                 ldr	x0, [sp, #192]
0314 64000014                 b	#400
0318 e3b700b9                 str	w3, [sp, #180]
031c e70300aa                 mov	x7, x0
0320 e05340f9                 ldr	x0, [sp, #160]
0324 e1031faa                 mov	x1, xzr
0328 1f0001eb                 cmp	x0, x1
032c 81000054                 b.ne	#16
0330 e10302aa                 mov	x1, x2
0334 e00307aa                 mov	x0, x7
0338 4e000014                 b	#312
033c 000200b4                 cbz	x0, #64
0340 04ef8cd2                 mov	x4, #26488
0344 0420a0f2                 movk	x4, #256, lsl #16
0348 0401c0f2                 movk	x4, #8, lsl #32
034c 050840b9                 ldr	w5, [x0, #8]
0350 a5005dd2                 eor	x5, x5, #0x800000000
0354 a81040f9                 ldr	x8, [x5, #32]
0358 9f0008eb                 cmp	x4, x8
035c 40010054                 b.eq	#40
0360 bf0004eb                 cmp	x5, x4
0364 00010054                 b.eq	#32
0368 e513bfa9                 stp	x5, x4, [sp, #-16]!
036c 2594fe97                 bl	#-372588
0370 e50741f8                 ldr	x5, [sp], #16
0374 45000034                 cbz	w5, #8
0378 03000014                 b	#12
037c e1031faa                 mov	x1, xzr
0380 02000014                 b	#8
0384 e10340b2                 orr	x1, xzr, #0x1
0388 3f000071                 cmp	w1, #0
038c e76700f9                 str	x7, [sp, #200]
0390 e24f00f9                 str	x2, [sp, #152]
0394 80040054                 b.eq	#144
0398 000200b4                 cbz	x0, #64
039c 05ef8cd2                 mov	x5, #26488
03a0 0520a0f2                 movk	x5, #256, lsl #16
03a4 0501c0f2                 movk	x5, #8, lsl #32
03a8 060840b9                 ldr	w6, [x0, #8]
03ac c6005dd2                 eor	x6, x6, #0x800000000
03b0 c81040f9                 ldr	x8, [x6, #32]
03b4 bf0008eb                 cmp	x5, x8
03b8 00010054                 b.eq	#32
03bc df0005eb                 cmp	x6, x5
03c0 c0000054                 b.eq	#24
03c4 e617bfa9                 stp	x6, x5, [sp, #-16]!
03c8 0e94fe97                 bl	#-372680
03cc e60741f8                 ldr	x6, [sp], #16
03d0 661a0034                 cbz	w6, #844
03d4 01000014                 b	#4
03d8 e10300aa                 mov	x1, x0
03dc 210100b4                 cbz	x1, #36
03e0 06708dd2                 mov	x6, #27520
03e4 0620a0f2                 movk	x6, #256, lsl #16
03e8 0601c0f2                 movk	x6, #8, lsl #32
03ec 280840b9                 ldr	w8, [x1, #8]
03f0 08015dd2                 eor	x8, x8, #0x800000000
03f4 1f0106eb                 cmp	x8, x6
03f8 61190054                 b.ne	#812
03fc 01000014                 b	#4
0400 e40301aa                 mov	x4, x1
0404 210c40b9                 ldr	w1, [x1, #12]
0408 21f07dd3                 lsl	x1, x1, #3
040c 3f0040f9                 ldr	xzr, [x1]
0410 fc6cfb97                 bl	#-1199120
0414 1f2003d5                 nop
0418 9fd080f2                 movk	xzr, #1668
041c 1fc080f2                 movk	xzr, #1536
0420 09000014                 b	#36
0424 e15340f9                 ldr	x1, [sp, #160]
0428 e9ff9fd2                 mov	x9, #65535
042c e9ffbff2                 movk	x9, #65535, lsl #16
0430 e9ffdff2                 movk	x9, #65535, lsl #32
0434 b36dfb97                 bl	#-1198388
0438 1f2003d5                 nop
043c 1fd580f2                 movk	xzr, #1704
0440 1fe080f2                 movk	xzr, #1792
0444 e14f40f9                 ldr	x1, [sp, #152]
0448 82034139                 ldrb	w2, [x28, #64]
044c 5f000071                 cmp	w2, #0
0450 01170054                 b.ne	#736
0454 08fc43d3                 lsr	x8, x0, #3
0458 282800b9                 str	w8, [x1, #40]
045c 220000ca                 eor	x2, x1, x0
0460 42fc55d3                 lsr	x2, x2, #21
0464 5f0000f1                 cmp	x2, #0
0468 21170054                 b.ne	#740
046c e06740f9                 ldr	x0, [sp, #200]
0470 82034139                 ldrb	w2, [x28, #64]
0474 5f000071                 cmp	w2, #0
0478 21170054                 b.ne	#740
047c 08fc43d3                 lsr	x8, x0, #3
0480 282c00b9                 str	w8, [x1, #44]
0484 220000ca                 eor	x2, x1, x0
0488 42fc55d3                 lsr	x2, x2, #21
048c 5f0000f1                 cmp	x2, #0
0490 41170054                 b.ne	#744
0494 022440b9                 ldr	w2, [x0, #36]
0498 42040011                 add	w2, w2, #1
049c 222400b9                 str	w2, [x1, #36]
04a0 e00301aa                 mov	x0, x1
04a4 e14b40f9                 ldr	x1, [sp, #144]
04a8 410100b4                 cbz	x1, #40
04ac 04008cd2                 mov	x4, #24576
04b0 0420a0f2                 movk	x4, #256, lsl #16
04b4 0401c0f2                 movk	x4, #8, lsl #32
04b8 250840b9                 ldr	w5, [x1, #8]
04bc a5005dd2                 eor	x5, x5, #0x800000000
04c0 a82440f9                 ldr	x8, [x5, #72]
04c4 9f0008eb                 cmp	x4, x8
04c8 41000054                 b.ne	#8
04cc 03000014                 b	#12
04d0 e2031faa                 mov	x2, xzr
04d4 02000014                 b	#8
04d8 e20340b2                 orr	x2, xzr, #0x1
04dc 5f000071                 cmp	w2, #0
04e0 81010054                 b.ne	#48
04e4 e06b00f9                 str	x0, [sp, #208]
04e8 039a91d2                 mov	x3, #36048
04ec 23c8a2f2                 movk	x3, #5697, lsl #16
04f0 e300c0f2                 movk	x3, #7, lsl #32
04f4 e20301aa                 mov	x2, x1
04f8 e10303aa                 mov	x1, x3
04fc c16cfb97                 bl	#-1199356
0500 1f2003d5                 nop
0504 1fee80f2                 movk	xzr, #1904
0508 1f0081f2                 movk	xzr, #2048
050c e06b40f9                 ldr	x0, [sp, #208]
0510 e2031faa                 mov	x2, xzr
0514 1f0002eb                 cmp	x0, x2
0518 00020054                 b.eq	#64
051c 400100b4                 cbz	x0, #40
0520 03558cd2                 mov	x3, #25256
0524 0320a0f2                 movk	x3, #256, lsl #16
0528 0301c0f2                 movk	x3, #8, lsl #32
052c 040840b9                 ldr	w4, [x0, #8]
0530 84005dd2                 eor	x4, x4, #0x800000000
0534 882040f9                 ldr	x8, [x4, #64]
0538 7f0008eb                 cmp	x3, x8
053c 41000054                 b.ne	#8
0540 03000014                 b	#12
0544 e2031faa                 mov	x2, xzr
0548 02000014                 b	#8
054c e20340b2                 orr	x2, xzr, #0x1
0550 5f000071                 cmp	w2, #0
0554 a0090054                 b.eq	#308
0558 e25740f9                 ldr	x2, [sp, #168]
055c e14b40f9                 ldr	x1, [sp, #144]
0560 830480d2                 mov	x3, #36
0564 2360238b                 add	x3, x1, x3, uxtx
0568 84034139                 ldrb	w4, [x28, #64]
056c 9f000071                 cmp	w4, #0
0570 e1100054                 b.ne	#540
0574 45fc43d3                 lsr	x5, x2, #3
0578 09fc43d3                 lsr	x9, x0, #3
057c e80305aa                 mov	x8, x5
0580 69fce888                 casal	w8, w9, [x3]
0584 1f01056b                 cmp	w8, w5
0588 e8079f9a                 cset	x8, ne
058c bf3b03d5                 dmb	ish
0590 04010052                 eor	w4, w8, #0x1
0594 620000ca                 eor	x2, x3, x0
0598 42fc55d3                 lsr	x2, x2, #21
059c 5f0000f1                 cmp	x2, #0
05a0 21100054                 b.ne	#516
05a4 82000012                 and	w2, w4, #0x1
05a8 882f42f9                 ldr	x8, [x28, #1112]
05ac 1f0140b9                 ldr	wzr, [x8]
05b0 5f000071                 cmp	w2, #0
05b4 c1000054                 b.ne	#24
05b8 e30301aa                 mov	x3, x1
05bc e10300aa                 mov	x1, x0
05c0 e14f00f9                 str	x1, [sp, #152]
05c4 e10303aa                 mov	x1, x3
05c8 b1feff17                 b	#-1340
05cc e2b740b9                 ldr	w2, [sp, #180]
05d0 e30301aa                 mov	x3, x1
05d4 5f000071                 cmp	w2, #0
05d8 00040054                 b.eq	#128
05dc 430100b4                 cbz	x3, #40
05e0 00008cd2                 mov	x0, #24576
05e4 0020a0f2                 movk	x0, #256, lsl #16
05e8 0001c0f2                 movk	x0, #8, lsl #32
05ec 640840b9                 ldr	w4, [x3, #8]
05f0 84005dd2                 eor	x4, x4, #0x800000000
05f4 882440f9                 ldr	x8, [x4, #72]
05f8 1f0008eb                 cmp	x0, x8
05fc 41000054                 b.ne	#8
0600 03000014                 b	#12
0604 e2031faa                 mov	x2, xzr
0608 02000014                 b	#8
060c e20340b2                 orr	x2, xzr, #0x1
0610 5f000071                 cmp	w2, #0
0614 60000054                 b.eq	#12
0618 e10303aa                 mov	x1, x3
061c 0a000014                 b	#40
0620 01e192d2                 mov	x1, #38664
0624 21c8a2f2                 movk	x1, #5697, lsl #16
0628 e100c0f2                 movk	x1, #7, lsl #32
062c e20303aa                 mov	x2, x3
0630 746cfb97                 bl	#-1199664
0634 1f2003d5                 nop
0638 9f1481f2                 movk	xzr, #2212
063c 1f4081f2                 movk	xzr, #2560
0640 e14b40f9                 ldr	x1, [sp, #144]
0644 23700091                 add	x3, x1, #28
0648 e0030032                 orr	w0, wzr, #0x1
064c 6a0000d1                 sub	x10, x3, #0
0650 4401e0b8                 ldaddal	w0, w4, [x10]
0654 bf3b03d5                 dmb	ish
0658 fd7b4fa9                 ldp	x29, x30, [sp, #240]
065c ff030491                 add	sp, sp, #256
0660 882b42f9                 ldr	x8, [x28, #1104]
0664 ff6328eb                 cmp	sp, x8
0668 680a0054                 b.hi	#332
066c c0035fd6                 ret
0670 fd7b4fa9                 ldp	x29, x30, [sp, #240]
0674 ff030491                 add	sp, sp, #256
0678 882b42f9                 ldr	x8, [x28, #1104]
067c ff6328eb                 cmp	sp, x8
0680 080a0054                 b.hi	#320
0684 c0035fd6                 ret
0688 e06b00f9                 str	x0, [sp, #208]
068c 03a993d2                 mov	x3, #40264
0690 c300a0f2                 movk	x3, #6, lsl #16
0694 0301c0f2                 movk	x3, #8, lsl #32
0698 80df40f9                 ldr	x0, [x28, #440]
069c 0ba00091                 add	x11, x0, #40
06a0 88e740f9                 ldr	x8, [x28, #456]
06a4 7f0108eb                 cmp	x11, x8
06a8 28090054                 b.hi	#292
06ac 8bdf00f9                 str	x11, [x28, #440]
06b0 ea0340b2                 orr	x10, xzr, #0x1
06b4 0a0000f9                 str	x10, [x0]
06b8 6a005dd2                 eor	x10, x3, #0x800000000
06bc 0a7c0129                 stp	w10, wzr, [x0, #8]
06c0 0a400091                 add	x10, x0, #16
06c4 5f0100f9                 str	xzr, [x10]
06c8 5ffd00a9                 stp	xzr, xzr, [x10, #8]
06cc bf3a03d5                 dmb	ishst
06d0 e10300aa                 mov	x1, x0
06d4 e06f00f9                 str	x0, [sp, #216]
06d8 4a6cfb97                 bl	#-1199832
06dc 1f2003d5                 nop
06e0 9f2981f2                 movk	xzr, #2380
06e4 1f6081f2                 movk	xzr, #2816
06e8 e06f40f9                 ldr	x0, [sp, #216]
06ec 3f000014                 b	#252
06f0 c0d1ffb4                 cbz	x0, #-1480
06f4 e00300f9                 str	x0, [sp]
06f8 029dfe97                 bl	#-363512
06fc 8bfeff17                 b	#-1492
0700 e80300aa                 mov	x8, x0
0704 bf91fe97                 bl	#-375044
0708 be88fe97                 bl	#-384264
070c fd8afe97                 bl	#-381964
0710 dcfeff17                 b	#-1168
0714 fb8afe97                 bl	#-381972
0718 f7feff17                 b	#-1060
071c e80300aa                 mov	x8, x0
0720 b891fe97                 bl	#-375072
0724 7792fe97                 bl	#-374308
0728 b688fe97                 bl	#-384296
072c b588fe97                 bl	#-384300
0730 222840b9                 ldr	w2, [x1, #40]
0734 42f07dd3                 lsl	x2, x2, #3
0738 e2e8ffb4                 cbz	x2, #-740
073c e20300f9                 str	x2, [sp]
0740 f09cfe97                 bl	#-363584
0744 44ffff17                 b	#-752
0748 ae88fe97                 bl	#-384328
074c 00e9ffb4                 cbz	x0, #-736
0750 e10300f9                 str	x1, [sp]
0754 ab9dfe97                 bl	#-362836
0758 45ffff17                 b	#-748
075c 222c40b9                 ldr	w2, [x1, #44]
0760 42f07dd3                 lsl	x2, x2, #3
0764 c2e8ffb4                 cbz	x2, #-744
0768 e20300f9                 str	x2, [sp]
076c e59cfe97                 bl	#-363628
0770 43ffff17                 b	#-756
0774 a388fe97                 bl	#-384372
0778 e0e8ffb4                 cbz	x0, #-740
077c e10300f9                 str	x1, [sp]
0780 a09dfe97                 bl	#-362880
0784 44ffff17                 b	#-752
0788 9e88fe97                 bl	#-384392
078c 640040b9                 ldr	w4, [x3]
0790 84f07dd3                 lsl	x4, x4, #3
0794 04efffb4                 cbz	x4, #-544
0798 e40300f9                 str	x4, [sp]
079c d99cfe97                 bl	#-363676
07a0 75ffff17                 b	#-556
07a4 00f0ffb4                 cbz	x0, #-512
07a8 e30300f9                 str	x3, [sp]
07ac 959dfe97                 bl	#-362924
07b0 7dffff17                 b	#-524
07b4 68f5ff10                 adr	x8, #-340
07b8 883702f9                 str	x8, [x28, #1128]
07bc f185fb17                 b	#-1173564
07c0 c8f5ff10                 adr	x8, #-328
07c4 883702f9                 str	x8, [x28, #1128]
07c8 ee85fb17                 b	#-1173576
07cc cd8afe97                 bl	#-382156
07d0 c0ffff17                 b	#-256
07d4 8b88fe97                 bl	#-384468
07d8 8a88fe97                 bl	#-384472
07dc 808342f9                 ldr	x0, [x28, #1280]
07e0 9f8302f9                 str	xzr, [x28, #1280]
07e4 9f8702f9                 str	xzr, [x28, #1288]
07e8 fd7b4fa9                 ldp	x29, x30, [sp, #240]
07ec ff030491                 add	sp, sp, #256
07f0 c484fe17                 b	#-388336
07f4 00000000                 udf	#0
