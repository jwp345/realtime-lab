0000 448b5608                 movl	8(%rsi), %r10d
0004 49bb000000ab177f0000     movabsq	$139739629879296, %r11
000e 4d03d3                   addq	%r11, %r10
0011 493bc2                   cmpq	%r10, %rax
0014 0f85c602f6ff             jne	-654650
001a 6690                     nop
001c 0f1f4000                 nopl	(%rax)
0020 89842400c0feff           movl	%eax, -81920(%rsp)
0027 55                       pushq	%rbp
0028 4883ec60                 subq	$96, %rsp
002c 41817f2000000000         cmpl	$0, 32(%r15)
0034 0f856c080000             jne	2156
003a 4889542420               movq	%rdx, 32(%rsp)
003f 4889742418               movq	%rsi, 24(%rsp)
0044 4c8bee                   movq	%rsi, %r13
0047 4983c524                 addq	$36, %r13
004b 458b5d00                 movl	(%r13), %r11d
004f 4585db                   testl	%r11d, %r11d
0052 0f8455060000             je	1621
0058 4f8d14dc                 leaq	(%r12,%r11,8), %r10
005c 33db                     xorl	%ebx, %ebx
005e 458b5a24                 movl	36(%r10), %r11d
0062 4183fbfe                 cmpl	$-2, %r11d
0066 0f846c060000             je	1644
006c 41ffc3                   incl	%r11d
006f 4183fb04                 cmpl	$4, %r11d
0073 0f8d77060000             jge	1655
0079 4d8bca                   movq	%r10, %r9
007c 49c1e903                 shrq	$3, %r9
0080 4885db                   testq	%rbx, %rbx
0083 0f85eb010000             jne	491
0089 4c8b5c2420               movq	32(%rsp), %r11
008e 418b6b08                 movl	8(%r11), %ebp
0092 498b87b8010000           movq	440(%r15), %rax
0099 4c8bc0                   movq	%rax, %r8
009c 4983c030                 addq	$48, %r8
00a0 4d3b87c8010000           cmpq	456(%r15), %r8
00a7 0f83b4050000             jae	1460
00ad 4d8987b8010000           movq	%r8, 440(%r15)
00b4 410f188000010000         prefetchnta	256(%r8)
00bc 48c70001000000           movq	$1, (%rax)
00c3 c74008a8620001           movl	$16802472, 8(%rax)
00ca 4489600c                 movl	%r12d, 12(%rax)
00ce 4c896010                 movq	%r12, 16(%rax)
00d2 4c896018                 movq	%r12, 24(%rax)
00d6 4c896020                 movq	%r12, 32(%rax)
00da 4c896028                 movq	%r12, 40(%rax)
00de 4c892c24                 movq	%r13, (%rsp)
00e2 4c89542408               movq	%r10, 8(%rsp)
00e7 44894c2410               movl	%r9d, 16(%rsp)
00ec 4c8bd0                   movq	%rax, %r10
00ef 4c89542428               movq	%r10, 40(%rsp)
00f4 498bf2                   movq	%r10, %rsi
00f7 e8e404f6ff               callq	-654108
00fc 0f1f84000c030000         nopl	780(%rax,%rax)
0104 48b8786700ac177f0000     movabsq	$139739646683000, %rax
010e 48be000000ab177f0000     movabsq	$139739629879296, %rsi
0118 4803f5                   addq	%rbp, %rsi
011b 4c8b5620                 movq	32(%rsi), %r10
011f 4c3bd0                   cmpq	%rax, %r10
0122 0f8550020000             jne	592
0128 81fd806b0001             cmpl	$16804736, %ebp
012e 0f85c8060000             jne	1736
0134 4c8b542420               movq	32(%rsp), %r10
0139 458b5a0c                 movl	12(%r10), %r11d
013d 4585db                   testl	%r11d, %r11d
0140 0f847e050000             je	1406
0146 4b8d34dc                 leaq	(%r12,%r11,8), %rsi
014a 488b6c2428               movq	40(%rsp), %rbp
014f e88c04f6ff               callq	-654196
0154 0f1f840064030001         nopl	16778084(%rax,%rax)
015c 488be8                   movq	%rax, %rbp
015f 41807f4000               cmpb	$0, 64(%r15)
0164 0f85d9020000             jne	729
016a 488b5c2428               movq	40(%rsp), %rbx
016f 4c8bdd                   movq	%rbp, %r11
0172 49c1eb03                 shrq	$3, %r11
0176 44895b28                 movl	%r11d, 40(%rbx)
017a 4c8bd3                   movq	%rbx, %r10
017d 4c8bdd                   movq	%rbp, %r11
0180 4d33da                   xorq	%r10, %r11
0183 49c1eb15                 shrq	$21, %r11
0187 4d85db                   testq	%r11, %r11
018a 741f                     je	31
018c 4885ed                   testq	%rbp, %rbp
018f 741a                     je	26
0191 49c1ea09                 shrq	$9, %r10
0195 48bf00200304187f0000     movabsq	$139741123256320, %rdi
019f 4903fa                   addq	%r10, %rdi
01a2 803f02                   cmpb	$2, (%rdi)
01a5 0f8559030000             jne	857
01ab 41807f4000               cmpb	$0, 64(%r15)
01b0 0f85c9020000             jne	713
01b6 8b6c2410                 movl	16(%rsp), %ebp
01ba 896b2c                   movl	%ebp, 44(%rbx)
01bd 4c8b6c2408               movq	8(%rsp), %r13
01c2 4d8bd5                   movq	%r13, %r10
01c5 4c8bdb                   movq	%rbx, %r11
01c8 4d33d3                   xorq	%r11, %r10
01cb 49c1ea15                 shrq	$21, %r10
01cf 4d85d2                   testq	%r10, %r10
01d2 741a                     je	26
01d4 49c1eb09                 shrq	$9, %r11
01d8 48bf00200304187f0000     movabsq	$139741123256320, %rdi
01e2 4903fb                   addq	%r11, %rdi
01e5 803f02                   cmpb	$2, (%rdi)
01e8 0f85c8020000             jne	712
01ee 458b5524                 movl	36(%r13), %r10d
01f2 41ffc2                   incl	%r10d
01f5 44895324                 movl	%r10d, 36(%rbx)
01f9 41807f4000               cmpb	$0, 64(%r15)
01fe 0f85ce010000             jne	462
0204 4c8bd3                   movq	%rbx, %r10
0207 49c1ea03                 shrq	$3, %r10
020b 4c8b2c24                 movq	(%rsp), %r13
020f 8bc5                     movl	%ebp, %eax
0211 f0                       lock
0212 450fb15500               cmpxchgl	%r10d, (%r13)
0217 400f94c5                 sete	%bpl
021b 400fb6ed                 movzbl	%bpl, %ebp
021f 85ed                     testl	%ebp, %ebp
0221 742c                     je	44
0223 4c8bd3                   movq	%rbx, %r10
0226 4d8bdd                   movq	%r13, %r11
0229 4d33d3                   xorq	%r11, %r10
022c 49c1ea15                 shrq	$21, %r10
0230 4d85d2                   testq	%r10, %r10
0233 741a                     je	26
0235 49c1eb09                 shrq	$9, %r11
0239 48bf00200304187f0000     movabsq	$139741123256320, %rdi
0243 4903fb                   addq	%r11, %rdi
0246 803f02                   cmpb	$2, (%rdi)
0249 0f85a6010000             jne	422
024f 4d8b9758040000           movq	1112(%r15), %r10
0256 418502                   testl	%eax, (%r10)
0259 85ed                     testl	%ebp, %ebp
025b 0f8401010000             je	257
0261 4883c460                 addq	$96, %rsp
0265 5d                       popq	%rbp
0266 493ba750040000           cmpq	1104(%r15), %rsp
026d 0f871d060000             ja	1565
0273 c3                       retq
0274 4c8b442420               movq	32(%rsp), %r8
0279 458b5808                 movl	8(%r8), %r11d
027d 4181fb806b0001           cmpl	$16804736, %r11d
0284 0f8556050000             jne	1366
028a 488b6c2420               movq	32(%rsp), %rbp
028f 448b5d0c                 movl	12(%rbp), %r11d
0293 4585db                   testl	%r11d, %r11d
0296 0f84ae040000             je	1198
029c 44894c2428               movl	%r9d, 40(%rsp)
02a1 48895c2410               movq	%rbx, 16(%rsp)
02a6 4c89542408               movq	%r10, 8(%rsp)
02ab 4c892c24                 movq	%r13, (%rsp)
02af 4b8d34dc                 leaq	(%r12,%r11,8), %rsi
02b3 e82803f6ff               callq	-654552
02b8 0f1f8400c8040003         nopl	50332872(%rax,%rax)
02c0 488be8                   movq	%rax, %rbp
02c3 41807f4000               cmpb	$0, 64(%r15)
02c8 0f85bb020000             jne	699
02ce 488b5c2410               movq	16(%rsp), %rbx
02d3 4c8bd3                   movq	%rbx, %r10
02d6 4c8bc5                   movq	%rbp, %r8
02d9 4d33c2                   xorq	%r10, %r8
02dc 4c8bdd                   movq	%rbp, %r11
02df 49c1eb03                 shrq	$3, %r11
02e3 44895b28                 movl	%r11d, 40(%rbx)
02e7 49c1e815                 shrq	$21, %r8
02eb 4d85c0                   testq	%r8, %r8
02ee 741f                     je	31
02f0 4885ed                   testq	%rbp, %rbp
02f3 741a                     je	26
02f5 49c1ea09                 shrq	$9, %r10
02f9 48bf00200304187f0000     movabsq	$139741123256320, %rdi
0303 4903fa                   addq	%r10, %rdi
0306 803f02                   cmpb	$2, (%rdi)
0309 0f8504030000             jne	772
030f 41807f4000               cmpb	$0, 64(%r15)
0314 0f8538020000             jne	568
031a 8b6c2428                 movl	40(%rsp), %ebp
031e 896b2c                   movl	%ebp, 44(%rbx)
0321 4c8b6c2408               movq	8(%rsp), %r13
0326 4d8bd5                   movq	%r13, %r10
0329 4c8bdb                   movq	%rbx, %r11
032c 4d33d3                   xorq	%r11, %r10
032f 49c1ea15                 shrq	$21, %r10
0333 4d85d2                   testq	%r10, %r10
0336 741a                     je	26
0338 49c1eb09                 shrq	$9, %r11
033c 48bf00200304187f0000     movabsq	$139741123256320, %rdi
0346 4903fb                   addq	%r11, %rdi
0349 803f02                   cmpb	$2, (%rdi)
034c 0f8573020000             jne	627
0352 458b5d24                 movl	36(%r13), %r11d
0356 41ffc3                   incl	%r11d
0359 44895b24                 movl	%r11d, 36(%rbx)
035d e997feffff               jmp	-361
0362 458b5d00                 movl	(%r13), %r11d
0366 4585db                   testl	%r11d, %r11d
0369 0f84ed030000             je	1005
036f 4f8d14dc                 leaq	(%r12,%r11,8), %r10
0373 e9e6fcffff               jmp	-794
0378 4833ff                   xorq	%rdi, %rdi
037b 4c8b9ea0000000           movq	160(%rsi), %r11
0382 498bd3                   movq	%r11, %rdx
0385 48c1e226                 shlq	$38, %rdx
0389 0f8921000000             jns	33
038f f3480fb8d2               popcntq	%rdx, %rdx
0394 488b5e28                 movq	40(%rsi), %rbx
0398 483b04d3                 cmpq	(%rbx,%rdx,8), %rax
039c 7415                     je	21
039e 490fbae31a               btq	$26, %r11
03a3 730b                     jae	11
03a5 49c1cb19                 rorq	$25, %r11
03a9 e829b3f8ff               callq	-478423
03ae eb03                     jmp	3
03b0 48ffc7                   incq	%rdi
03b3 4885ff                   testq	%rdi, %rdi
03b6 0f846cfdffff             je	-660
03bc 81fd78e80000             cmpl	$59512, %ebp
03c2 0f85e6030000             jne	998
03c8 488b6c2420               movq	32(%rsp), %rbp
03cd e98dfdffff               jmp	-627
03d2 4d8b5728                 movq	40(%r15), %r10
03d6 4d85d2                   testq	%r10, %r10
03d9 0f84ae020000             je	686
03df 4d8b5f38                 movq	56(%r15), %r11
03e3 4f896c13f8               movq	%r13, -8(%r11,%r10)
03e8 4983c2f8                 addq	$-8, %r10
03ec 4d895728                 movq	%r10, 40(%r15)
03f0 e90ffeffff               jmp	-497
03f5 4d8b5748                 movq	72(%r15), %r10
03f9 4d8b5f58                 movq	88(%r15), %r11
03fd f0                       lock
03fe 834424c000               addl	$0, -64(%rsp)
0403 803f00                   cmpb	$0, (%rdi)
0406 0f8443feffff             je	-445
040c 448827                   movb	%r12b, (%rdi)
040f 4d85d2                   testq	%r10, %r10
0412 751d                     jne	29
0414 498bf7                   movq	%r15, %rsi
0417 49ba9096dc18187f0000     movabsq	$139741473052304, %r10
0421 41ffd2                   callq	*%r10
0424 0f1f840000000000         nopl	(%rax,%rax)
042c e91efeffff               jmp	-482
0431 4b897c13f8               movq	%rdi, -8(%r11,%r10)
0436 4983c2f8                 addq	$-8, %r10
043a 4d895748                 movq	%r10, 72(%r15)
043e e90cfeffff               jmp	-500
0443 488b5c2428               movq	40(%rsp), %rbx
0448 448b5b28                 movl	40(%rbx), %r11d
044c 4585db                   testl	%r11d, %r11d
044f 0f841afdffff             je	-742
0455 4d8b5728                 movq	40(%r15), %r10
0459 498bfb                   movq	%r11, %rdi
045c 48c1e703                 shlq	$3, %rdi
0460 4d85d2                   testq	%r10, %r10
0463 0f84a7020000             je	679
0469 4d8b5f38                 movq	56(%r15), %r11
046d 4b897c13f8               movq	%rdi, -8(%r11,%r10)
0472 4983c2f8                 addq	$-8, %r10
0476 4d895728                 movq	%r10, 40(%r15)
047a e9f0fcffff               jmp	-784
047f 448b5b2c                 movl	44(%rbx), %r11d
0483 4585db                   testl	%r11d, %r11d
0486 0f842afdffff             je	-726
048c 4d8b5728                 movq	40(%r15), %r10
0490 498bfb                   movq	%r11, %rdi
0493 48c1e703                 shlq	$3, %rdi
0497 4d85d2                   testq	%r10, %r10
049a 0f848d020000             je	653
04a0 4d8b5f38                 movq	56(%r15), %r11
04a4 4b897c13f8               movq	%rdi, -8(%r11,%r10)
04a9 4983c2f8                 addq	$-8, %r10
04ad 4d895728                 movq	%r10, 40(%r15)
04b1 e900fdffff               jmp	-768
04b6 4d8b5748                 movq	72(%r15), %r10
04ba 4d8b5f58                 movq	88(%r15), %r11
04be f0                       lock
04bf 834424c000               addl	$0, -64(%rsp)
04c4 803f00                   cmpb	$0, (%rdi)
04c7 0f8421fdffff             je	-735
04cd 448827                   movb	%r12b, (%rdi)
04d0 4d85d2                   testq	%r10, %r10
04d3 751d                     jne	29
04d5 498bf7                   movq	%r15, %rsi
04d8 49ba9096dc18187f0000     movabsq	$139741473052304, %r10
04e2 41ffd2                   callq	*%r10
04e5 0f1f840000000000         nopl	(%rax,%rax)
04ed e9fcfcffff               jmp	-772
04f2 4b897c13f8               movq	%rdi, -8(%r11,%r10)
04f7 4983c2f8                 addq	$-8, %r10
04fb 4d895748                 movq	%r10, 72(%r15)
04ff e9eafcffff               jmp	-790
0504 4d8b5758                 movq	88(%r15), %r10
0508 4d8b5f48                 movq	72(%r15), %r11
050c f0                       lock
050d 834424c000               addl	$0, -64(%rsp)
0512 803f00                   cmpb	$0, (%rdi)
0515 0f8490fcffff             je	-880
051b 448827                   movb	%r12b, (%rdi)
051e 4d85db                   testq	%r11, %r11
0521 751d                     jne	29
0523 498bf7                   movq	%r15, %rsi
0526 49ba9096dc18187f0000     movabsq	$139741473052304, %r10
0530 41ffd2                   callq	*%r10
0533 0f1f840000000000         nopl	(%rax,%rax)
053b e96bfcffff               jmp	-917
0540 4b897c1af8               movq	%rdi, -8(%r10,%r11)
0545 4983c3f8                 addq	$-8, %r11
0549 4d895f48                 movq	%r11, 72(%r15)
054d e959fcffff               jmp	-935
0552 448b532c                 movl	44(%rbx), %r10d
0556 4585d2                   testl	%r10d, %r10d
0559 0f84bbfdffff             je	-581
055f 4d8b5f28                 movq	40(%r15), %r11
0563 498bfa                   movq	%r10, %rdi
0566 48c1e703                 shlq	$3, %rdi
056a 4d85db                   testq	%r11, %r11
056d 0f8401020000             je	513
0573 4d8b5738                 movq	56(%r15), %r10
0577 4b897c1af8               movq	%rdi, -8(%r10,%r11)
057c 4983c3f8                 addq	$-8, %r11
0580 4d895f28                 movq	%r11, 40(%r15)
0584 e991fdffff               jmp	-623
0589 488b5c2410               movq	16(%rsp), %rbx
058e 448b5328                 movl	40(%rbx), %r10d
0592 4585d2                   testl	%r10d, %r10d
0595 0f8438fdffff             je	-712
059b 4d8b5f28                 movq	40(%r15), %r11
059f 498bfa                   movq	%r10, %rdi
05a2 48c1e703                 shlq	$3, %rdi
05a6 4d85db                   testq	%r11, %r11
05a9 0f84e2010000             je	482
05af 4d8b5738                 movq	56(%r15), %r10
05b3 4b897c1af8               movq	%rdi, -8(%r10,%r11)
05b8 4983c3f8                 addq	$-8, %r11
05bc 4d895f28                 movq	%r11, 40(%r15)
05c0 e90efdffff               jmp	-754
05c5 4d8b5758                 movq	88(%r15), %r10
05c9 4d8b5f48                 movq	72(%r15), %r11
05cd f0                       lock
05ce 834424c000               addl	$0, -64(%rsp)
05d3 803f00                   cmpb	$0, (%rdi)
05d6 0f8476fdffff             je	-650
05dc 448827                   movb	%r12b, (%rdi)
05df 4d85db                   testq	%r11, %r11
05e2 751d                     jne	29
05e4 498bf7                   movq	%r15, %rsi
05e7 49ba9096dc18187f0000     movabsq	$139741473052304, %r10
05f1 41ffd2                   callq	*%r10
05f4 0f1f840000000000         nopl	(%rax,%rax)
05fc e951fdffff               jmp	-687
0601 4b897c1af8               movq	%rdi, -8(%r10,%r11)
0606 4983c3f8                 addq	$-8, %r11
060a 4d895f48                 movq	%r11, 72(%r15)
060e e93ffdffff               jmp	-705
0613 4d8b5758                 movq	88(%r15), %r10
0617 4d8b5f48                 movq	72(%r15), %r11
061b f0                       lock
061c 834424c000               addl	$0, -64(%rsp)
0621 803f00                   cmpb	$0, (%rdi)
0624 0f84e5fcffff             je	-795
062a 448827                   movb	%r12b, (%rdi)
062d 4d85db                   testq	%r11, %r11
0630 751d                     jne	29
0632 498bf7                   movq	%r15, %rsi
0635 49ba9096dc18187f0000     movabsq	$139741473052304, %r10
063f 41ffd2                   callq	*%r10
0642 0f1f840000000000         nopl	(%rax,%rax)
064a e9c0fcffff               jmp	-832
064f 4b897c1af8               movq	%rdi, -8(%r10,%r11)
0654 4983c3f8                 addq	$-8, %r11
0658 4d895f48                 movq	%r11, 72(%r15)
065c e9aefcffff               jmp	-850
0661 44894c2410               movl	%r9d, 16(%rsp)
0666 4c89542408               movq	%r10, 8(%rsp)
066b 4c892c24                 movq	%r13, (%rsp)
066f 48bea86200ac177f0000     movabsq	$139739646681768, %rsi
0679 6690                     nop
067b e8e0e0f9ff               callq	-401184
0680 0f1f840090080004         nopl	67111056(%rax,%rax)
0688 e95ffaffff               jmp	-1441
068d 498bfd                   movq	%r13, %rdi
0690 498bf7                   movq	%r15, %rsi
0693 49ba7096dc18187f0000     movabsq	$139741473052272, %r10
069d 41ffd2                   callq	*%r10
06a0 0f1f840000000000         nopl	(%rax,%rax)
06a8 e957fbffff               jmp	-1193
06ad be5cffffff               movl	$4294967132, %esi
06b2 488b6c2418               movq	24(%rsp), %rbp
06b7 e8a45af6ff               callq	-632156
06bc 0f1f8400cc080005         nopl	83888332(%rax,%rax)
06c4 bef6ffffff               movl	$4294967286, %esi
06c9 6690                     nop
06cb e8905af6ff               callq	-632176
06d0 0f1f8400e0080006         nopl	100665568(%rax,%rax)
06d8 be45ffffff               movl	$4294967109, %esi
06dd 418beb                   movl	%r11d, %ebp
06e0 666690                   nop
06e3 e8785af6ff               callq	-632200
06e8 0f1f8400f8080007         nopl	117442808(%rax,%rax)
06f0 be45ffffff               movl	$4294967109, %esi
06f5 4c891424                 movq	%r10, (%rsp)
06f9 48895c2408               movq	%rbx, 8(%rsp)
06fe 44895c2414               movl	%r11d, 20(%rsp)
0703 e8585af6ff               callq	-632232
0708 0f1f840018090008         nopl	134220056(%rax,%rax)
0710 498bf7                   movq	%r15, %rsi
0713 49ba7096dc18187f0000     movabsq	$139741473052272, %r10
071d 41ffd2                   callq	*%r10
0720 0f1f840000000000         nopl	(%rax,%rax)
0728 e942faffff               jmp	-1470
072d 498bf7                   movq	%r15, %rsi
0730 49ba7096dc18187f0000     movabsq	$139741473052272, %r10
073a 41ffd2                   callq	*%r10
073d 0f1f840000000000         nopl	(%rax,%rax)
0745 e96cfaffff               jmp	-1428
074a bef6ffffff               movl	$4294967286, %esi
074f e80c5af6ff               callq	-632308
0754 0f1f840064090009         nopl	150997348(%rax,%rax)
075c be5cffffff               movl	$4294967132, %esi
0761 488beb                   movq	%rbx, %rbp
0764 666690                   nop
0767 e8f459f6ff               callq	-632332
076c 0f1f84007c09000a         nopl	167774588(%rax,%rax)
0774 498bf7                   movq	%r15, %rsi
0777 49ba7096dc18187f0000     movabsq	$139741473052272, %r10
0781 41ffd2                   callq	*%r10
0784 0f1f840000000000         nopl	(%rax,%rax)
078c e989fbffff               jmp	-1143
0791 498bf7                   movq	%r15, %rsi
0794 49ba7096dc18187f0000     movabsq	$139741473052272, %r10
079e 41ffd2                   callq	*%r10
07a1 0f1f840000000000         nopl	(%rax,%rax)
07a9 e925fbffff               jmp	-1243
07ae bedeffffff               movl	$4294967262, %esi
07b3 48ff742408               pushq	8(%rsp)
07b8 488f0424                 popq	(%rsp)
07bc 48ff742418               pushq	24(%rsp)
07c1 488f442408               popq	8(%rsp)
07c6 48ff742428               pushq	40(%rsp)
07cb 488f442418               popq	24(%rsp)
07d0 666690                   nop
07d3 e88859f6ff               callq	-632440
07d8 0f1f8400e809000b         nopl	184551912(%rax,%rax)
07e0 bedeffffff               movl	$4294967262, %esi
07e5 4c891424                 movq	%r10, (%rsp)
07e9 48895c2410               movq	%rbx, 16(%rsp)
07ee 90                       nop
07ef e86c59f6ff               callq	-632468
07f4 0f1f8400040a000c         nopl	201329156(%rax,%rax)
07fc bedeffffff               movl	$4294967262, %esi
0801 48ff742408               pushq	8(%rsp)
0806 488f0424                 popq	(%rsp)
080a 48ff742418               pushq	24(%rsp)
080f 488f442408               popq	8(%rsp)
0814 48ff742428               pushq	40(%rsp)
0819 488f442418               popq	24(%rsp)
081e 90                       nop
081f e83c59f6ff               callq	-632516
0824 0f1f8400340a000d         nopl	218106420(%rax,%rax)
082c be45ffffff               movl	$4294967109, %esi
0831 4c891424                 movq	%r10, (%rsp)
0835 48ff742418               pushq	24(%rsp)
083a 488f442408               popq	8(%rsp)
083f e81c59f6ff               callq	-632548
0844 0f1f8400540a000e         nopl	234883668(%rax,%rax)
084c be45ffffff               movl	$4294967109, %esi
0851 4c891424                 movq	%r10, (%rsp)
0855 48895c2408               movq	%rbx, 8(%rsp)
085a 48ff742418               pushq	24(%rsp)
085f 488f442410               popq	16(%rsp)
0864 666690                   nop
0867 e8f458f6ff               callq	-632588
086c 0f1f84007c0a000f         nopl	251660924(%rax,%rax)
0874 488bf0                   movq	%rax, %rsi
0877 eb0d                     jmp	13
0879 488bf0                   movq	%rax, %rsi
087c eb08                     jmp	8
087e 488bf0                   movq	%rax, %rsi
0881 eb03                     jmp	3
0883 488bf0                   movq	%rax, %rsi
0886 4883c460                 addq	$96, %rsp
088a 5d                       popq	%rbp
088b e95003faff               jmp	-392368
0890 49ba06e08e08187f0000     movabsq	$139741199523846, %r10
089a 4d899768040000           movq	%r10, 1128(%r15)
08a1 e9ba69f6ff               jmp	-628294
08a6 e8555ef4ff               callq	-762283
08ab e98af7ffff               jmp	-2166
