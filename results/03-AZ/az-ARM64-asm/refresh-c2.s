0000 280840b9                 ldr	w8, [x1, #8]
0004 3f01086b                 cmp	w9, w8
0008 40000054                 b.eq	#8
000c 6d65fd17                 b	#-682572
0010 1f2003d5                 nop
0014 e95340d1                 sub	x9, sp, #20, lsl #12
0018 3f0100f9                 str	xzr, [x9]
001c ff8301d1                 sub	sp, sp, #96
0020 fd7b05a9                 stp	x29, x30, [sp, #80]
0024 88440018                 ldr	w8, #2192
0028 892340b9                 ldr	w9, [x28, #32]
002c 1f0109eb                 cmp	x8, x9
0030 81430054                 b.ne	#2160
0034 33900091                 add	x19, x1, #36
0038 6afedf88                 ldar	w10, [x19]
003c 4ef17dd3                 lsl	x14, x10, #3
0040 e20f00f9                 str	x2, [sp, #24]
0044 ef0301aa                 mov	x15, x1
0048 2e3300b4                 cbz	x14, #1636
004c f5031faa                 mov	x21, xzr
0050 ca2540b9                 ldr	w10, [x14, #36]
0054 4b050011                 add	w11, w10, #1
0058 5f090031                 cmn	w10, #2
005c e0330054                 b.eq	#1660
0060 7f110071                 cmp	w11, #4
0064 6a340054                 b.ge	#1676
0068 ccfd43d3                 lsr	x12, x14, #3
006c 350f00b5                 cbnz	x21, #484
0070 f00f40f9                 ldr	x16, [sp, #24]
0074 1d0a40b9                 ldr	w29, [x16, #8]
0078 80df40f9                 ldr	x0, [x28, #440]
007c 8ae740f9                 ldr	x10, [x28, #456]
0080 0bc00091                 add	x11, x0, #48
0084 7f010aeb                 cmp	x11, x10
0088 422e0054                 b.hs	#1480
008c ea0340b2                 orr	x10, xzr, #0x1
0090 8bdf00f9                 str	x11, [x28, #440]
0094 0a0000f9                 str	x10, [x0]
0098 0d20a0d2                 mov	x13, #16777216
009c 0d558cf2                 movk	x13, #25256
00a0 706180f9                 prfm	pstl1keep, [x11, #192]
00a4 0d0800b9                 str	w13, [x0, #8]
00a8 0a400091                 add	x10, x0, #16
00ac 1f0c00b9                 str	wzr, [x0, #12]
00b0 5f7d00a9                 stp	xzr, xzr, [x10]
00b4 5f7d01a9                 stp	xzr, xzr, [x10, #16]
00b8 f33f00a9                 stp	x19, x15, [sp]
00bc ee0b00f9                 str	x14, [sp, #16]
00c0 ec770429                 stp	w12, w29, [sp, #32]
00c4 bf3a03d5                 dmb	ishst
00c8 eb2740b9                 ldr	w11, [sp, #36]
00cc 6a015dd2                 eor	x10, x11, #0x800000000
00d0 e01700f9                 str	x0, [sp, #40]
00d4 5d1140f9                 ldr	x29, [x10, #32]
00d8 ea1b00f9                 str	x10, [sp, #48]
00dc e10300aa                 mov	x1, x0
00e0 f865fd97                 bl	#-682016
00e4 1f2003d5                 nop
00e8 9f6280f2                 movk	xzr, #788
00ec 1f0080f2                 movk	xzr, #0
00f0 00ef8cd2                 mov	x0, #26488
00f4 0020a0f2                 movk	x0, #256, lsl #16
00f8 0001c0f2                 movk	x0, #8, lsl #32
00fc bf0300eb                 cmp	x29, x0
0100 61120054                 b.ne	#588
0104 0b20a0d2                 mov	x11, #16777216
0108 0b708df2                 movk	x11, #27520
010c ea2740b9                 ldr	w10, [sp, #36]
0110 5f010b6b                 cmp	w10, w11
0114 81380054                 b.ne	#1808
0118 ea0f40f9                 ldr	x10, [sp, #24]
011c 4b0d40b9                 ldr	w11, [x10, #12]
0120 61f17dd3                 lsl	x1, x11, #3
0124 012d00b4                 cbz	x1, #1440
0128 e665fd97                 bl	#-682088
012c 1f2003d5                 nop
0130 9f6b80f2                 movk	xzr, #860
0134 1f2080f2                 movk	xzr, #256
0138 f30300aa                 mov	x19, x0
013c 8a03c139                 ldrsb	w10, [x28, #64]
0140 4a170035                 cbnz	w10, #744
0144 f41740f9                 ldr	x20, [sp, #40]
0148 eb0314aa                 mov	x11, x20
014c ea0313aa                 mov	x10, x19
0150 4a010bca                 eor	x10, x10, x11
0154 6cfe43d3                 lsr	x12, x19, #3
0158 4afd55d3                 lsr	x10, x10, #21
015c 8c2a00b9                 str	w12, [x20, #40]
0160 2a0100b4                 cbz	x10, #36
0164 130100b4                 cbz	x19, #32
0168 6afd49d3                 lsr	x10, x11, #9
016c 0becbfd2                 mov	x11, #4284481536
0170 8be4dff2                 movk	x11, #65316, lsl #32
0174 60010a8b                 add	x0, x11, x10
0178 0a00c039                 ldrsb	w10, [x0]
017c 5f090071                 cmp	w10, #2
0180 011b0054                 b.ne	#864
0184 8b03c139                 ldrsb	w11, [x28, #64]
0188 8b160035                 cbnz	w11, #720
018c f60b40f9                 ldr	x22, [sp, #16]
0190 ea0314aa                 mov	x10, x20
0194 eb0316aa                 mov	x11, x22
0198 6b010aca                 eor	x11, x11, x10
019c 6bfd55d3                 lsr	x11, x11, #21
01a0 fd2340b9                 ldr	w29, [sp, #32]
01a4 9d2e00b9                 str	w29, [x20, #44]
01a8 0b0100b4                 cbz	x11, #32
01ac 4afd49d3                 lsr	x10, x10, #9
01b0 0becbfd2                 mov	x11, #4284481536
01b4 8be4dff2                 movk	x11, #65316, lsl #32
01b8 60010a8b                 add	x0, x11, x10
01bc 0b00c039                 ldrsb	w11, [x0]
01c0 7f090071                 cmp	w11, #2
01c4 01160054                 b.ne	#704
01c8 ca2640b9                 ldr	w10, [x22, #36]
01cc 4b050011                 add	w11, w10, #1
01d0 8b2600b9                 str	w11, [x20, #36]
01d4 f50314aa                 mov	x21, x20
01d8 8b03c139                 ldrsb	w11, [x28, #64]
01dc 8b0e0035                 cbnz	w11, #464
01e0 aafe43d3                 lsr	x10, x21, #3
01e4 f30340f9                 ldr	x19, [sp]
01e8 e8031daa                 mov	x8, x29
01ec 6afee888                 casal	w8, w10, [x19]
01f0 1f011d6b                 cmp	w8, w29
01f4 f4179f9a                 cset	x20, eq
01f8 b4010034                 cbz	w20, #52
01fc ea0313aa                 mov	x10, x19
0200 eb0315aa                 mov	x11, x21
0204 6b010aca                 eor	x11, x11, x10
0208 6bfd55d3                 lsr	x11, x11, #21
020c 0b0100b4                 cbz	x11, #32
0210 4afd49d3                 lsr	x10, x10, #9
0214 0becbfd2                 mov	x11, #4284481536
0218 8be4dff2                 movk	x11, #65316, lsl #32
021c 60010a8b                 add	x0, x11, x10
0220 0a00c039                 ldrsb	w10, [x0]
0224 5f090071                 cmp	w10, #2
0228 210d0054                 b.ne	#420
022c 8a2f42f9                 ldr	x10, [x28, #1112]
0230 5f0140b9                 ldr	wzr, [x10]
0234 34080034                 cbz	w20, #260
0238 fd7b45a9                 ldp	x29, x30, [sp, #80]
023c ff830191                 add	sp, sp, #96
0240 882b42f9                 ldr	x8, [x28, #1104]
0244 ff6328eb                 cmp	sp, x8
0248 68320054                 b.hi	#1612
024c c0035fd6                 ret
0250 ed0f40f9                 ldr	x13, [sp, #24]
0254 ab0940b9                 ldr	w11, [x13, #8]
0258 0a20a0d2                 mov	x10, #16777216
025c 0a708df2                 movk	x10, #27520
0260 7f010a6b                 cmp	w11, w10
0264 e12c0054                 b.ne	#1436
0268 fd0f40f9                 ldr	x29, [sp, #24]
026c aa0f40b9                 ldr	w10, [x29, #12]
0270 41f17dd3                 lsl	x1, x10, #3
0274 a12700b4                 cbz	x1, #1268
0278 f33f00a9                 stp	x19, x15, [sp]
027c ee0b00f9                 str	x14, [sp, #16]
0280 f51300f9                 str	x21, [sp, #32]
0284 ec2b00b9                 str	w12, [sp, #40]
0288 8e65fd97                 bl	#-682440
028c 1f2003d5                 nop
0290 9f9780f2                 movk	xzr, #1212
0294 1f6080f2                 movk	xzr, #768
0298 8b03c139                 ldrsb	w11, [x28, #64]
029c f30300aa                 mov	x19, x0
02a0 4b160035                 cbnz	w11, #712
02a4 f51340f9                 ldr	x21, [sp, #32]
02a8 eb0315aa                 mov	x11, x21
02ac ea0313aa                 mov	x10, x19
02b0 4a010bca                 eor	x10, x10, x11
02b4 6dfe43d3                 lsr	x13, x19, #3
02b8 4afd55d3                 lsr	x10, x10, #21
02bc ad2a00b9                 str	w13, [x21, #40]
02c0 2a0100b4                 cbz	x10, #36
02c4 130100b4                 cbz	x19, #32
02c8 6afd49d3                 lsr	x10, x11, #9
02cc 0becbfd2                 mov	x11, #4284481536
02d0 8be4dff2                 movk	x11, #65316, lsl #32
02d4 60010a8b                 add	x0, x11, x10
02d8 0b00c039                 ldrsb	w11, [x0]
02dc 7f090071                 cmp	w11, #2
02e0 a1180054                 b.ne	#788
02e4 8a03c139                 ldrsb	w10, [x28, #64]
02e8 aa120035                 cbnz	w10, #596
02ec f60b40f9                 ldr	x22, [sp, #16]
02f0 ea0315aa                 mov	x10, x21
02f4 eb0316aa                 mov	x11, x22
02f8 6b010aca                 eor	x11, x11, x10
02fc 6bfd55d3                 lsr	x11, x11, #21
0300 fd2b40b9                 ldr	w29, [sp, #40]
0304 bd2e00b9                 str	w29, [x21, #44]
0308 0b0100b4                 cbz	x11, #32
030c 4afd49d3                 lsr	x10, x10, #9
0310 0becbfd2                 mov	x11, #4284481536
0314 8be4dff2                 movk	x11, #65316, lsl #32
0318 60010a8b                 add	x0, x11, x10
031c 0a00c039                 ldrsb	w10, [x0]
0320 5f090071                 cmp	w10, #2
0324 a1130054                 b.ne	#628
0328 cb2640b9                 ldr	w11, [x22, #36]
032c 6a050011                 add	w10, w11, #1
0330 aa2600b9                 str	w10, [x21, #36]
0334 a9ffff17                 b	#-348
0338 6afedf88                 ldar	w10, [x19]
033c 4ef17dd3                 lsl	x14, x10, #3
0340 ee2100b4                 cbz	x14, #1084
0344 ef0740f9                 ldr	x15, [sp, #8]
0348 42ffff17                 b	#-760
034c e41b40f9                 ldr	x4, [sp, #48]
0350 e50340b2                 orr	x5, xzr, #0x1
0354 895040f9                 ldr	x9, [x4, #160]
0358 805040fd                 ldr	d0, [x4, #160]
035c 8901c836                 tbz	w9, #25, #48
0360 0054665f                 shl	d0, d0, #38
0364 0058200e                 cnt	v0.8b, v0.8b
0368 00b8310e                 addv	b0, v0.8b
036c 0300669e                 fmov	x3, d0
0370 811440f9                 ldr	x1, [x4, #40]
0374 257863f8                 ldr	x5, [x1, x3, lsl #3]
0378 a50000ca                 eor	x5, x5, x0
037c 850000b4                 cbz	x5, #16
0380 6900d036                 tbz	w9, #26, #12
0384 2965c993                 ror	x9, x9, #25
0388 3a8cfd97                 bl	#-642840
038c c5ebffb4                 cbz	x5, #-648
0390 0b00a0d2                 movz	x11, #0, lsl #16
0394 0b0f9df2                 movk	x11, #59512
0398 ea2740b9                 ldr	w10, [sp, #36]
039c 5f010b6b                 cmp	w10, w11
03a0 61220054                 b.ne	#1100
03a4 f30f40f9                 ldr	x19, [sp, #24]
03a8 65ffff17                 b	#-620
03ac 8a1740f9                 ldr	x10, [x28, #40]
03b0 6a1600b4                 cbz	x10, #716
03b4 8b1f40f9                 ldr	x11, [x28, #56]
03b8 4c2100d1                 sub	x12, x10, #8
03bc 6a010a8b                 add	x10, x11, x10
03c0 56811ff8                 stur	x22, [x10, #-8]
03c4 8c1700f9                 str	x12, [x28, #40]
03c8 86ffff17                 b	#-488
03cc 8a2740f9                 ldr	x10, [x28, #72]
03d0 8b2f40f9                 ldr	x11, [x28, #88]
03d4 bf3b03d5                 dmb	ish
03d8 0c00c039                 ldrsb	w12, [x0]
03dc 8cf2ff34                 cbz	w12, #-432
03e0 1f000039                 strb	wzr, [x0]
03e4 8a0100b5                 cbnz	x10, #48
03e8 e1031caa                 mov	x1, x28
03ec c9000010                 adr	x9, #24
03f0 89d701f9                 str	x9, [x28, #936]
03f4 08aa9cd2                 mov	x8, #58704
03f8 2895a2f2                 movk	x8, #5289, lsl #16
03fc a8e4dff2                 movk	x8, #65317, lsl #32
0400 00013fd6                 blr	x8
0404 1f2003d5                 nop
0408 1f0080f2                 movk	xzr, #0
040c 1f0080f2                 movk	xzr, #0
0410 87ffff17                 b	#-484
0414 4c2100d1                 sub	x12, x10, #8
0418 6a010a8b                 add	x10, x11, x10
041c 40811ff8                 stur	x0, [x10, #-8]
0420 8c2700f9                 str	x12, [x28, #72]
0424 82ffff17                 b	#-504
0428 f41740f9                 ldr	x20, [sp, #40]
042c 8b2a40b9                 ldr	w11, [x20, #40]
0430 60f17dd3                 lsl	x0, x11, #3
0434 a0e8ffb4                 cbz	x0, #-748
0438 8a1740f9                 ldr	x10, [x28, #40]
043c aa1600b4                 cbz	x10, #724
0440 8b1f40f9                 ldr	x11, [x28, #56]
0444 4c2100d1                 sub	x12, x10, #8
0448 6a010a8b                 add	x10, x11, x10
044c 40811ff8                 stur	x0, [x10, #-8]
0450 8c1700f9                 str	x12, [x28, #40]
0454 3dffff17                 b	#-780
0458 8a2e40b9                 ldr	w10, [x20, #44]
045c 40f17dd3                 lsl	x0, x10, #3
0460 60e9ffb4                 cbz	x0, #-724
0464 8a1740f9                 ldr	x10, [x28, #40]
0468 aa1600b4                 cbz	x10, #724
046c 8b1f40f9                 ldr	x11, [x28, #56]
0470 4c2100d1                 sub	x12, x10, #8
0474 6a010a8b                 add	x10, x11, x10
0478 40811ff8                 stur	x0, [x10, #-8]
047c 8c1700f9                 str	x12, [x28, #40]
0480 43ffff17                 b	#-756
0484 8a2740f9                 ldr	x10, [x28, #72]
0488 8b2f40f9                 ldr	x11, [x28, #88]
048c bf3b03d5                 dmb	ish
0490 0d00c039                 ldrsb	w13, [x0]
0494 ade9ff34                 cbz	w13, #-716
0498 1f000039                 strb	wzr, [x0]
049c 8a0100b5                 cbnz	x10, #48
04a0 e1031caa                 mov	x1, x28
04a4 c9000010                 adr	x9, #24
04a8 89d701f9                 str	x9, [x28, #936]
04ac 08aa9cd2                 mov	x8, #58704
04b0 2895a2f2                 movk	x8, #5289, lsl #16
04b4 a8e4dff2                 movk	x8, #65317, lsl #32
04b8 00013fd6                 blr	x8
04bc 1f2003d5                 nop
04c0 1f0080f2                 movk	xzr, #0
04c4 1f0080f2                 movk	xzr, #0
04c8 40ffff17                 b	#-768
04cc 4c2100d1                 sub	x12, x10, #8
04d0 6a010a8b                 add	x10, x11, x10
04d4 40811ff8                 stur	x0, [x10, #-8]
04d8 8c2700f9                 str	x12, [x28, #72]
04dc 3bffff17                 b	#-788
04e0 8a2f40f9                 ldr	x10, [x28, #88]
04e4 8b2740f9                 ldr	x11, [x28, #72]
04e8 bf3b03d5                 dmb	ish
04ec 0c00c039                 ldrsb	w12, [x0]
04f0 ace4ff34                 cbz	w12, #-876
04f4 1f000039                 strb	wzr, [x0]
04f8 8b0100b5                 cbnz	x11, #48
04fc e1031caa                 mov	x1, x28
0500 c9000010                 adr	x9, #24
0504 89d701f9                 str	x9, [x28, #936]
0508 08aa9cd2                 mov	x8, #58704
050c 2895a2f2                 movk	x8, #5289, lsl #16
0510 a8e4dff2                 movk	x8, #65317, lsl #32
0514 00013fd6                 blr	x8
0518 1f2003d5                 nop
051c 1f0080f2                 movk	xzr, #0
0520 1f0080f2                 movk	xzr, #0
0524 18ffff17                 b	#-928
0528 6c2100d1                 sub	x12, x11, #8
052c 4a010b8b                 add	x10, x10, x11
0530 40811ff8                 stur	x0, [x10, #-8]
0534 8c2700f9                 str	x12, [x28, #72]
0538 13ffff17                 b	#-948
053c ab2e40b9                 ldr	w11, [x21, #44]
0540 60f17dd3                 lsl	x0, x11, #3
0544 40edffb4                 cbz	x0, #-600
0548 8a1740f9                 ldr	x10, [x28, #40]
054c 4a1200b4                 cbz	x10, #584
0550 8b1f40f9                 ldr	x11, [x28, #56]
0554 4c2100d1                 sub	x12, x10, #8
0558 6a010a8b                 add	x10, x11, x10
055c 40811ff8                 stur	x0, [x10, #-8]
0560 8c1700f9                 str	x12, [x28, #40]
0564 62ffff17                 b	#-632
0568 f51340f9                 ldr	x21, [sp, #32]
056c aa2a40b9                 ldr	w10, [x21, #40]
0570 40f17dd3                 lsl	x0, x10, #3
0574 a0e9ffb4                 cbz	x0, #-716
0578 8a1740f9                 ldr	x10, [x28, #40]
057c 2a1200b4                 cbz	x10, #580
0580 8b1f40f9                 ldr	x11, [x28, #56]
0584 4c2100d1                 sub	x12, x10, #8
0588 6a010a8b                 add	x10, x11, x10
058c 40811ff8                 stur	x0, [x10, #-8]
0590 8c1700f9                 str	x12, [x28, #40]
0594 45ffff17                 b	#-748
0598 8a2740f9                 ldr	x10, [x28, #72]
059c 8b2f40f9                 ldr	x11, [x28, #88]
05a0 bf3b03d5                 dmb	ish
05a4 0c00c039                 ldrsb	w12, [x0]
05a8 0cecff34                 cbz	w12, #-640
05ac 1f000039                 strb	wzr, [x0]
05b0 8a0100b5                 cbnz	x10, #48
05b4 e1031caa                 mov	x1, x28
05b8 c9000010                 adr	x9, #24
05bc 89d701f9                 str	x9, [x28, #936]
05c0 08aa9cd2                 mov	x8, #58704
05c4 2895a2f2                 movk	x8, #5289, lsl #16
05c8 a8e4dff2                 movk	x8, #65317, lsl #32
05cc 00013fd6                 blr	x8
05d0 1f2003d5                 nop
05d4 1f0080f2                 movk	xzr, #0
05d8 1f0080f2                 movk	xzr, #0
05dc 53ffff17                 b	#-692
05e0 4c2100d1                 sub	x12, x10, #8
05e4 6a010a8b                 add	x10, x11, x10
05e8 40811ff8                 stur	x0, [x10, #-8]
05ec 8c2700f9                 str	x12, [x28, #72]
05f0 4effff17                 b	#-712
05f4 8a2f40f9                 ldr	x10, [x28, #88]
05f8 8b2740f9                 ldr	x11, [x28, #72]
05fc bf3b03d5                 dmb	ish
0600 0d00c039                 ldrsb	w13, [x0]
0604 0de7ff34                 cbz	w13, #-800
0608 1f000039                 strb	wzr, [x0]
060c 8b0100b5                 cbnz	x11, #48
0610 e1031caa                 mov	x1, x28
0614 c9000010                 adr	x9, #24
0618 89d701f9                 str	x9, [x28, #936]
061c 08aa9cd2                 mov	x8, #58704
0620 2895a2f2                 movk	x8, #5289, lsl #16
0624 a8e4dff2                 movk	x8, #65317, lsl #32
0628 00013fd6                 blr	x8
062c 1f2003d5                 nop
0630 1f0080f2                 movk	xzr, #0
0634 1f0080f2                 movk	xzr, #0
0638 2bffff17                 b	#-852
063c 6c2100d1                 sub	x12, x11, #8
0640 4a010b8b                 add	x10, x10, x11
0644 40811ff8                 stur	x0, [x10, #-8]
0648 8c2700f9                 str	x12, [x28, #72]
064c 26ffff17                 b	#-872
0650 f33f00a9                 stp	x19, x15, [sp]
0654 ee0b00f9                 str	x14, [sp, #16]
0658 ec770429                 stp	w12, w29, [sp, #32]
065c 01558cd2                 mov	x1, #25256
0660 0120a0f2                 movk	x1, #256, lsl #16
0664 0101c0f2                 movk	x1, #8, lsl #32
0668 769afe97                 bl	#-366120
066c 1f2003d5                 nop
0670 9f1381f2                 movk	xzr, #2204
0674 1f8080f2                 movk	xzr, #1024
0678 93feff17                 b	#-1460
067c e1031caa                 mov	x1, x28
0680 e00316aa                 mov	x0, x22
0684 c9000010                 adr	x9, #24
0688 89d701f9                 str	x9, [x28, #936]
068c 08a69cd2                 mov	x8, #58672
0690 2895a2f2                 movk	x8, #5289, lsl #16
0694 a8e4dff2                 movk	x8, #65317, lsl #32
0698 00013fd6                 blr	x8
069c 1f2003d5                 nop
06a0 1f0080f2                 movk	xzr, #0
06a4 1f0080f2                 movk	xzr, #0
06a8 cefeff17                 b	#-1224
06ac fd0301aa                 mov	x29, x1
06b0 61148012                 mov	w1, #-164
06b4 4380fd97                 bl	#-655092
06b8 1f2003d5                 nop
06bc 1f1d81f2                 movk	xzr, #2280
06c0 1fa080f2                 movk	xzr, #1280
06c4 21018012                 mov	w1, #-10
06c8 3e80fd97                 bl	#-655112
06cc 1f2003d5                 nop
06d0 9f1f81f2                 movk	xzr, #2300
06d4 1fc080f2                 movk	xzr, #1536
06d8 41178012                 mov	w1, #-187
06dc fd030a2a                 mov	w29, w10
06e0 3880fd97                 bl	#-655136
06e4 1f2003d5                 nop
06e8 9f2281f2                 movk	xzr, #2324
06ec 1fe080f2                 movk	xzr, #1792
06f0 41178012                 mov	w1, #-187
06f4 ee5700a9                 stp	x14, x21, [sp]
06f8 eb1700b9                 str	w11, [sp, #20]
06fc ef1300f9                 str	x15, [sp, #32]
0700 3080fd97                 bl	#-655168
0704 1f2003d5                 nop
0708 9f2681f2                 movk	xzr, #2356
070c 1f0081f2                 movk	xzr, #2048
0710 e1031caa                 mov	x1, x28
0714 c9000010                 adr	x9, #24
0718 89d701f9                 str	x9, [x28, #936]
071c 08a69cd2                 mov	x8, #58672
0720 2895a2f2                 movk	x8, #5289, lsl #16
0724 a8e4dff2                 movk	x8, #65317, lsl #32
0728 00013fd6                 blr	x8
072c 1f2003d5                 nop
0730 1f0080f2                 movk	xzr, #0
0734 1f0080f2                 movk	xzr, #0
0738 84feff17                 b	#-1520
073c e1031caa                 mov	x1, x28
0740 c9000010                 adr	x9, #24
0744 89d701f9                 str	x9, [x28, #936]
0748 08a69cd2                 mov	x8, #58672
074c 2895a2f2                 movk	x8, #5289, lsl #16
0750 a8e4dff2                 movk	x8, #65317, lsl #32
0754 00013fd6                 blr	x8
0758 1f2003d5                 nop
075c 1f0080f2                 movk	xzr, #0
0760 1f0080f2                 movk	xzr, #0
0764 8afeff17                 b	#-1496
0768 21018012                 mov	w1, #-10
076c 1580fd97                 bl	#-655276
0770 1f2003d5                 nop
0774 1f3481f2                 movk	xzr, #2464
0778 1f2081f2                 movk	xzr, #2304
077c 61148012                 mov	w1, #-164
0780 fd0315aa                 mov	x29, x21
0784 0f80fd97                 bl	#-655300
0788 1f2003d5                 nop
078c 1f3781f2                 movk	xzr, #2488
0790 1f4081f2                 movk	xzr, #2560
0794 e1031caa                 mov	x1, x28
0798 c9000010                 adr	x9, #24
079c 89d701f9                 str	x9, [x28, #936]
07a0 08a69cd2                 mov	x8, #58672
07a4 2895a2f2                 movk	x8, #5289, lsl #16
07a8 a8e4dff2                 movk	x8, #65317, lsl #32
07ac 00013fd6                 blr	x8
07b0 1f2003d5                 nop
07b4 1f0080f2                 movk	xzr, #0
07b8 1f0080f2                 movk	xzr, #0
07bc ccfeff17                 b	#-1232
07c0 e1031caa                 mov	x1, x28
07c4 c9000010                 adr	x9, #24
07c8 89d701f9                 str	x9, [x28, #936]
07cc 08a69cd2                 mov	x8, #58672
07d0 2895a2f2                 movk	x8, #5289, lsl #16
07d4 a8e4dff2                 movk	x8, #65317, lsl #32
07d8 00013fd6                 blr	x8
07dc 1f2003d5                 nop
07e0 1f0080f2                 movk	xzr, #0
07e4 1f0080f2                 movk	xzr, #0
07e8 b0feff17                 b	#-1344
07ec 21048012                 mov	w1, #-34
07f0 f47ffd97                 bl	#-655408
07f4 1f2003d5                 nop
07f8 9f4481f2                 movk	xzr, #2596
07fc 1f6081f2                 movk	xzr, #2816
0800 e80f40f9                 ldr	x8, [sp, #24]
0804 e81300f9                 str	x8, [sp, #32]
0808 21048012                 mov	w1, #-34
080c ee0300f9                 str	x14, [sp]
0810 f53f01a9                 stp	x21, x15, [sp, #16]
0814 eb7ffd97                 bl	#-655444
0818 1f2003d5                 nop
081c 1f4981f2                 movk	xzr, #2632
0820 1f8081f2                 movk	xzr, #3072
0824 21048012                 mov	w1, #-34
0828 e67ffd97                 bl	#-655464
082c 1f2003d5                 nop
0830 9f4b81f2                 movk	xzr, #2652
0834 1fa081f2                 movk	xzr, #3328
0838 41178012                 mov	w1, #-187
083c ee3f00a9                 stp	x14, x15, [sp]
0840 e07ffd97                 bl	#-655488
0844 1f2003d5                 nop
0848 9f4e81f2                 movk	xzr, #2676
084c 1fc081f2                 movk	xzr, #3584
0850 41178012                 mov	w1, #-187
0854 ee5700a9                 stp	x14, x21, [sp]
0858 ef0b00f9                 str	x15, [sp, #16]
085c d97ffd97                 bl	#-655516
0860 1f2003d5                 nop
0864 1f5281f2                 movk	xzr, #2704
0868 1fe081f2                 movk	xzr, #3840
086c e10300aa                 mov	x1, x0
0870 06000014                 b	#24
0874 e10300aa                 mov	x1, x0
0878 04000014                 b	#16
087c e10300aa                 mov	x1, x0
0880 02000014                 b	#8
0884 e10300aa                 mov	x1, x0
0888 fd7b45a9                 ldp	x29, x30, [sp, #80]
088c ff830191                 add	sp, sp, #96
0890 ecb3fe17                 b	#-340048
0894 68cdff10                 adr	x8, #-1620
0898 883702f9                 str	x8, [x28, #1128]
089c e97dfd17                 b	#-657500
08a0 08108bd2                 mov	x8, #22656
08a4 8820a2f2                 movk	x8, #4356, lsl #16
08a8 a8e4dff2                 movk	x8, #65317, lsl #32
08ac 00013fd6                 blr	x8
08b0 e1fdff17                 b	#-2172
08b4 00000000                 udf	#0
