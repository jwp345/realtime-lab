0000 280840b9                 ldr	w8, [x1, #8]
0004 3f01086b                 cmp	w9, w8
0008 c0010054                 b.eq	#56
000c 4d6bfb17                 b	#-1200844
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
004c ffc303d1                 sub	sp, sp, #240
0050 fd7b0ea9                 stp	x29, x30, [sp, #224]
0054 28010018                 ldr	w8, #36
0058 892340b9                 ldr	w9, [x28, #32]
005c 1f0109eb                 cmp	x8, x9
0060 e0000054                 b.eq	#28
0064 08108bd2                 mov	x8, #22656
0068 888ca4f2                 movk	x8, #9316, lsl #16
006c 68f0dff2                 movk	x8, #65411, lsl #32
0070 00013fd6                 blr	x8
0074 02000014                 b	#8
0078 00000000                 udf	#0
007c e10b09a9                 stp	x1, x2, [sp, #144]
0080 410100b4                 cbz	x1, #40
0084 04008cd2                 mov	x4, #24576
0088 0420a0f2                 movk	x4, #256, lsl #16
008c 040dc0f2                 movk	x4, #104, lsl #32
0090 250840b9                 ldr	w5, [x1, #8]
0094 050dc0f2                 movk	x5, #104, lsl #32
0098 a82440f9                 ldr	x8, [x5, #72]
009c 9f0008eb                 cmp	x4, x8
00a0 41000054                 b.ne	#8
00a4 03000014                 b	#12
00a8 e0031faa                 mov	x0, xzr
00ac 02000014                 b	#8
00b0 e00340b2                 orr	x0, xzr, #0x1
00b4 1f000071                 cmp	w0, #0
00b8 61010054                 b.ne	#44
00bc 00218cd2                 mov	x0, #24840
00c0 20c8a2f2                 movk	x0, #5697, lsl #16
00c4 e000c0f2                 movk	x0, #7, lsl #32
00c8 e20301aa                 mov	x2, x1
00cc e10300aa                 mov	x1, x0
00d0 dc6bfb97                 bl	#-1200272
00d4 1f2003d5                 nop
00d8 9f6080f2                 movk	xzr, #772
00dc 1f0080f2                 movk	xzr, #0
00e0 e14b40f9                 ldr	x1, [sp, #144]
00e4 820480d2                 mov	x2, #36
00e8 206862b8                 ldr	w0, [x1, x2]
00ec 00f07dd3                 lsl	x0, x0, #3
00f0 bf3903d5                 dmb	ishld
00f4 e30301aa                 mov	x3, x1
00f8 e4077eb2                 orr	x4, xzr, #0xc
00fc 5f0004eb                 cmp	x2, x4
0100 e1000054                 b.ne	#28
0104 e8031faa                 mov	x8, xzr
0108 7f0008eb                 cmp	x3, x8
010c 80000054                 b.eq	#16
0110 82034139                 ldrb	w2, [x28, #64]
0114 5f000071                 cmp	w2, #0
0118 61200054                 b.ne	#1036
011c 400100b4                 cbz	x0, #40
0120 03558cd2                 mov	x3, #25256
0124 0320a0f2                 movk	x3, #256, lsl #16
0128 030dc0f2                 movk	x3, #104, lsl #32
012c 040840b9                 ldr	w4, [x0, #8]
0130 040dc0f2                 movk	x4, #104, lsl #32
0134 882040f9                 ldr	x8, [x4, #64]
0138 7f0008eb                 cmp	x3, x8
013c c11f0054                 b.ne	#1016
0140 01000014                 b	#4
0144 e05300f9                 str	x0, [sp, #160]
0148 e2031faa                 mov	x2, xzr
014c 1f0002eb                 cmp	x0, x2
0150 a01a0054                 b.eq	#852
0154 022440b9                 ldr	w2, [x0, #36]
0158 5f080031                 cmn	w2, #2
015c 401a0054                 b.eq	#840
0160 42040011                 add	w2, w2, #1
0164 5f100071                 cmp	w2, #4
0168 cb040054                 b.lt	#152
016c 42100051                 sub	w2, w2, #4
0170 e10302aa                 mov	x1, x2
0174 e20f1f32                 orr	w2, wzr, #0x1e
0178 326dfb97                 bl	#-1198904
017c 1f2003d5                 nop
0180 9f7580f2                 movk	xzr, #940
0184 1f2080f2                 movk	xzr, #256
0188 e0ab00b9                 str	w0, [sp, #168]
018c 2d6dfb97                 bl	#-1198924
0190 1f2003d5                 nop
0194 1f7880f2                 movk	xzr, #960
0198 1f4080f2                 movk	xzr, #512
019c e2030032                 orr	w2, wzr, #0x1
01a0 e1ab40b9                 ldr	w1, [sp, #168]
01a4 21100012                 and	w1, w1, #0x1f
01a8 4220c11a                 lsl	w2, w2, w1
01ac e10300aa                 mov	x1, x0
01b0 e9ff9fd2                 mov	x9, #65535
01b4 e9ffbff2                 movk	x9, #65535, lsl #16
01b8 e9ffdff2                 movk	x9, #65535, lsl #32
01bc 616cfb97                 bl	#-1199740
01c0 1f2003d5                 nop
01c4 1f7e80f2                 movk	xzr, #1008
01c8 1f6080f2                 movk	xzr, #768
01cc 1f000071                 cmp	w0, #0
01d0 e3079f9a                 cset	x3, ne
01d4 1f000071                 cmp	w0, #0
01d8 e05340f9                 ldr	x0, [sp, #160]
01dc 61000054                 b.ne	#12
01e0 e55340f9                 ldr	x5, [sp, #160]
01e4 05000014                 b	#20
01e8 042c40b9                 ldr	w4, [x0, #44]
01ec 84f07dd3                 lsl	x4, x4, #3
01f0 e50300aa                 mov	x5, x0
01f4 e00304aa                 mov	x0, x4
01f8 e10300aa                 mov	x1, x0
01fc 04000014                 b	#16
0200 e50300aa                 mov	x5, x0
0204 e10305aa                 mov	x1, x5
0208 0300a052                 movz	w3, #0, lsl #16
020c e24f40f9                 ldr	x2, [sp, #152]
0210 e0031faa                 mov	x0, xzr
0214 5f0000eb                 cmp	x2, x0
0218 e3af00b9                 str	w3, [sp, #172]
021c a0030054                 b.eq	#116
0220 03558cd2                 mov	x3, #25256
0224 0320a0f2                 movk	x3, #256, lsl #16
0228 030dc0f2                 movk	x3, #104, lsl #32
022c 80df40f9                 ldr	x0, [x28, #440]
0230 0bc00091                 add	x11, x0, #48
0234 88e740f9                 ldr	x8, [x28, #456]
0238 7f0108eb                 cmp	x11, x8
023c 28180054                 b.hi	#772
0240 8bdf00f9                 str	x11, [x28, #440]
0244 ea0340b2                 orr	x10, xzr, #0x1
0248 0a0000f9                 str	x10, [x0]
024c ea03032a                 mov	w10, w3
0250 0a7c0129                 stp	w10, wzr, [x0, #8]
0254 0a400091                 add	x10, x0, #16
0258 5f7d00a9                 stp	xzr, xzr, [x10]
025c 5f7d01a9                 stp	xzr, xzr, [x10, #16]
0260 bf3a03d5                 dmb	ishst
0264 e40302aa                 mov	x4, x2
0268 e20301aa                 mov	x2, x1
026c e30304aa                 mov	x3, x4
0270 e10300aa                 mov	x1, x0
0274 e05b00f9                 str	x0, [sp, #176]
0278 726bfb97                 bl	#-1200696
027c 1f2003d5                 nop
0280 9f9580f2                 movk	xzr, #1196
0284 1f8080f2                 movk	xzr, #1024
0288 e05b40f9                 ldr	x0, [sp, #176]
028c 1a000014                 b	#104
0290 03558cd2                 mov	x3, #25256
0294 0320a0f2                 movk	x3, #256, lsl #16
0298 030dc0f2                 movk	x3, #104, lsl #32
029c 80df40f9                 ldr	x0, [x28, #440]
02a0 0bc00091                 add	x11, x0, #48
02a4 88e740f9                 ldr	x8, [x28, #456]
02a8 7f0108eb                 cmp	x11, x8
02ac e8140054                 b.hi	#668
02b0 8bdf00f9                 str	x11, [x28, #440]
02b4 ea0340b2                 orr	x10, xzr, #0x1
02b8 0a0000f9                 str	x10, [x0]
02bc ea03032a                 mov	w10, w3
02c0 0a7c0129                 stp	w10, wzr, [x0, #8]
02c4 0a400091                 add	x10, x0, #16
02c8 5f7d00a9                 stp	xzr, xzr, [x10]
02cc 5f7d01a9                 stp	xzr, xzr, [x10, #16]
02d0 bf3a03d5                 dmb	ishst
02d4 e20301aa                 mov	x2, x1
02d8 e10300aa                 mov	x1, x0
02dc e05f00f9                 str	x0, [sp, #184]
02e0 586bfb97                 bl	#-1200800
02e4 1f2003d5                 nop
02e8 9fa280f2                 movk	xzr, #1300
02ec 1fa080f2                 movk	xzr, #1280
02f0 e05f40f9                 ldr	x0, [sp, #184]
02f4 e14b40f9                 ldr	x1, [sp, #144]
02f8 410100b4                 cbz	x1, #40
02fc 04008cd2                 mov	x4, #24576
0300 0420a0f2                 movk	x4, #256, lsl #16
0304 040dc0f2                 movk	x4, #104, lsl #32
0308 250840b9                 ldr	w5, [x1, #8]
030c 050dc0f2                 movk	x5, #104, lsl #32
0310 a82440f9                 ldr	x8, [x5, #72]
0314 9f0008eb                 cmp	x4, x8
0318 41000054                 b.ne	#8
031c 03000014                 b	#12
0320 e2031faa                 mov	x2, xzr
0324 02000014                 b	#8
0328 e20340b2                 orr	x2, xzr, #0x1
032c 5f000071                 cmp	w2, #0
0330 81010054                 b.ne	#48
0334 e06300f9                 str	x0, [sp, #192]
0338 03218cd2                 mov	x3, #24840
033c 23c8a2f2                 movk	x3, #5697, lsl #16
0340 e300c0f2                 movk	x3, #7, lsl #32
0344 e20301aa                 mov	x2, x1
0348 e10303aa                 mov	x1, x3
034c 3d6bfb97                 bl	#-1200908
0350 1f2003d5                 nop
0354 1fb080f2                 movk	xzr, #1408
0358 1fc080f2                 movk	xzr, #1536
035c e06340f9                 ldr	x0, [sp, #192]
0360 e2031faa                 mov	x2, xzr
0364 1f0002eb                 cmp	x0, x2
0368 00020054                 b.eq	#64
036c 400100b4                 cbz	x0, #40
0370 03558cd2                 mov	x3, #25256
0374 0320a0f2                 movk	x3, #256, lsl #16
0378 030dc0f2                 movk	x3, #104, lsl #32
037c 040840b9                 ldr	w4, [x0, #8]
0380 040dc0f2                 movk	x4, #104, lsl #32
0384 882040f9                 ldr	x8, [x4, #64]
0388 7f0008eb                 cmp	x3, x8
038c 41000054                 b.ne	#8
0390 03000014                 b	#12
0394 e2031faa                 mov	x2, xzr
0398 02000014                 b	#8
039c e20340b2                 orr	x2, xzr, #0x1
03a0 5f000071                 cmp	w2, #0
03a4 c0080054                 b.eq	#280
03a8 e25340f9                 ldr	x2, [sp, #160]
03ac e14b40f9                 ldr	x1, [sp, #144]
03b0 830480d2                 mov	x3, #36
03b4 2360238b                 add	x3, x1, x3, uxtx
03b8 84034139                 ldrb	w4, [x28, #64]
03bc 9f000071                 cmp	w4, #0
03c0 810c0054                 b.ne	#400
03c4 45fc43d3                 lsr	x5, x2, #3
03c8 09fc43d3                 lsr	x9, x0, #3
03cc e80305aa                 mov	x8, x5
03d0 69fce888                 casal	w8, w9, [x3]
03d4 1f01056b                 cmp	w8, w5
03d8 e8079f9a                 cset	x8, ne
03dc bf3b03d5                 dmb	ish
03e0 04010052                 eor	w4, w8, #0x1
03e4 620000ca                 eor	x2, x3, x0
03e8 42fc55d3                 lsr	x2, x2, #21
03ec 5f0000f1                 cmp	x2, #0
03f0 c10b0054                 b.ne	#376
03f4 82000012                 and	w2, w4, #0x1
03f8 882f42f9                 ldr	x8, [x28, #1112]
03fc 1f0140b9                 ldr	wzr, [x8]
0400 5f000071                 cmp	w2, #0
0404 e0e3ff54                 b.eq	#-900
0408 e3af40b9                 ldr	w3, [sp, #172]
040c 7f000071                 cmp	w3, #0
0410 e0030054                 b.eq	#124
0414 410100b4                 cbz	x1, #40
0418 03008cd2                 mov	x3, #24576
041c 0320a0f2                 movk	x3, #256, lsl #16
0420 030dc0f2                 movk	x3, #104, lsl #32
0424 240840b9                 ldr	w4, [x1, #8]
0428 040dc0f2                 movk	x4, #104, lsl #32
042c 882440f9                 ldr	x8, [x4, #72]
0430 7f0008eb                 cmp	x3, x8
0434 41000054                 b.ne	#8
0438 03000014                 b	#12
043c e2031faa                 mov	x2, xzr
0440 02000014                 b	#8
0444 e20340b2                 orr	x2, xzr, #0x1
0448 5f000071                 cmp	w2, #0
044c 61010054                 b.ne	#44
0450 00688dd2                 mov	x0, #27456
0454 20c8a2f2                 movk	x0, #5697, lsl #16
0458 e000c0f2                 movk	x0, #7, lsl #32
045c e20301aa                 mov	x2, x1
0460 e10300aa                 mov	x1, x0
0464 f76afb97                 bl	#-1201188
0468 1f2003d5                 nop
046c 1fd380f2                 movk	xzr, #1688
0470 1f0081f2                 movk	xzr, #2048
0474 e14b40f9                 ldr	x1, [sp, #144]
0478 23700091                 add	x3, x1, #28
047c e0030032                 orr	w0, wzr, #0x1
0480 6a0000d1                 sub	x10, x3, #0
0484 4401e0b8                 ldaddal	w0, w4, [x10]
0488 bf3b03d5                 dmb	ish
048c fd7b4ea9                 ldp	x29, x30, [sp, #224]
0490 ffc30391                 add	sp, sp, #240
0494 882b42f9                 ldr	x8, [x28, #1104]
0498 ff6328eb                 cmp	sp, x8
049c e8060054                 b.hi	#220
04a0 c0035fd6                 ret
04a4 fd7b4ea9                 ldp	x29, x30, [sp, #224]
04a8 ffc30391                 add	sp, sp, #240
04ac 882b42f9                 ldr	x8, [x28, #1104]
04b0 ff6328eb                 cmp	sp, x8
04b4 88060054                 b.hi	#208
04b8 c0035fd6                 ret
04bc e06300f9                 str	x0, [sp, #192]
04c0 03a993d2                 mov	x3, #40264
04c4 c300a0f2                 movk	x3, #6, lsl #16
04c8 030dc0f2                 movk	x3, #104, lsl #32
04cc 80df40f9                 ldr	x0, [x28, #440]
04d0 0ba00091                 add	x11, x0, #40
04d4 88e740f9                 ldr	x8, [x28, #456]
04d8 7f0108eb                 cmp	x11, x8
04dc a8050054                 b.hi	#180
04e0 8bdf00f9                 str	x11, [x28, #440]
04e4 ea0340b2                 orr	x10, xzr, #0x1
04e8 0a0000f9                 str	x10, [x0]
04ec ea03032a                 mov	w10, w3
04f0 0a7c0129                 stp	w10, wzr, [x0, #8]
04f4 0a400091                 add	x10, x0, #16
04f8 5f0100f9                 str	xzr, [x10]
04fc 5ffd00a9                 stp	xzr, xzr, [x10, #8]
0500 bf3a03d5                 dmb	ishst
0504 e10300aa                 mov	x1, x0
0508 e06700f9                 str	x0, [sp, #200]
050c cd6afb97                 bl	#-1201356
0510 1f2003d5                 nop
0514 1fe880f2                 movk	xzr, #1856
0518 1f2081f2                 movk	xzr, #2304
051c e06740f9                 ldr	x0, [sp, #200]
0520 21000014                 b	#132
0524 c0dfffb4                 cbz	x0, #-1032
0528 e00300f9                 str	x0, [sp]
052c 459dfe97                 bl	#-363244
0530 fbfeff17                 b	#-1044
0534 e80300aa                 mov	x8, x0
0538 0292fe97                 bl	#-374776
053c 2188fe97                 bl	#-384892
0540 608afe97                 bl	#-382592
0544 48ffff17                 b	#-736
0548 5e8afe97                 bl	#-382600
054c 62ffff17                 b	#-632
0550 640040b9                 ldr	w4, [x3]
0554 84f07dd3                 lsl	x4, x4, #3
0558 64f3ffb4                 cbz	x4, #-404
055c e40300f9                 str	x4, [sp]
0560 389dfe97                 bl	#-363296
0564 98ffff17                 b	#-416
0568 60f4ffb4                 cbz	x0, #-372
056c e30300f9                 str	x3, [sp]
0570 f49dfe97                 bl	#-362544
0574 a0ffff17                 b	#-384
0578 e8f8ff10                 adr	x8, #-228
057c 883702f9                 str	x8, [x28, #1128]
0580 9084fb17                 b	#-1174976
0584 48f9ff10                 adr	x8, #-216
0588 883702f9                 str	x8, [x28, #1128]
058c 8d84fb17                 b	#-1174988
0590 4c8afe97                 bl	#-382672
0594 dcffff17                 b	#-144
0598 808342f9                 ldr	x0, [x28, #1280]
059c 9f8302f9                 str	xzr, [x28, #1280]
05a0 9f8702f9                 str	xzr, [x28, #1288]
05a4 fd7b4ea9                 ldp	x29, x30, [sp, #224]
05a8 ffc30391                 add	sp, sp, #240
05ac 6583fe17                 b	#-389740
