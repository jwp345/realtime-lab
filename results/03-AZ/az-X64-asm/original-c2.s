0000 448b5608                 movl	8(%rsi), %r10d
0004 49bb000000e3ba7f0000     movabsq	$140440649072640, %r11
000e 4d03d3                   addq	%r11, %r10
0011 493bc2                   cmpq	%r10, %rax
0014 0f85e6d2f5ff             jne	-666906
001a 6690                     nop
001c 0f1f4000                 nopl	(%rax)
0020 89842400c0feff           movl	%eax, -81920(%rsp)
0027 55                       pushq	%rbp
0028 4883ec60                 subq	$96, %rsp
002c 41817f2000000000         cmpl	$0, 32(%r15)
0034 0f857b090000             jne	2427
003a 48893424                 movq	%rsi, (%rsp)
003e 4c8bf6                   movq	%rsi, %r14
0041 4983c624                 addq	$36, %r14
0045 458b16                   movl	(%r14), %r10d
0048 4585d2                   testl	%r10d, %r10d
004b 0f84f5070000             je	2037
0051 4c8bc2                   movq	%rdx, %r8
0054 448b4a08                 movl	8(%rdx), %r9d
0058 4f8d2cd4                 leaq	(%r12,%r10,8), %r13
005c 48b8786700e4ba7f0000     movabsq	$140440665876344, %rax
0066 48be000000e3ba7f0000     movabsq	$140440649072640, %rsi
0070 4903f1                   addq	%r9, %rsi
0073 4c8b5e20                 movq	32(%rsi), %r11
0077 4c3bd8                   cmpq	%rax, %r11
007a 0f8500020000             jne	512
0080 4181f9806b0001           cmpl	$16804736, %r9d
0087 0f85d3070000             jne	2003
008d 4d8bd8                   movq	%r8, %r11
0090 458b5524                 movl	36(%r13), %r10d
0094 4183fafe                 cmpl	$-2, %r10d
0098 0f8420080000             je	2080
009e 41ffc2                   incl	%r10d
00a1 4183fa04                 cmpl	$4, %r10d
00a5 0f8d29080000             jge	2089
00ab 498b87b8010000           movq	440(%r15), %rax
00b2 4c8bd0                   movq	%rax, %r10
00b5 4983c230                 addq	$48, %r10
00b9 4d3b97c8010000           cmpq	456(%r15), %r10
00c0 0f833b050000             jae	1339
00c6 4d8997b8010000           movq	%r10, 440(%r15)
00cd 410f188200010000         prefetchnta	256(%r10)
00d5 48c70001000000           movq	$1, (%rax)
00dc c74008a8620001           movl	$16802472, 8(%rax)
00e3 4489600c                 movl	%r12d, 12(%rax)
00e7 4c896010                 movq	%r12, 16(%rax)
00eb 4c896018                 movq	%r12, 24(%rax)
00ef 4c896020                 movq	%r12, 32(%rax)
00f3 4c896028                 movq	%r12, 40(%rax)
00f7 4c89442408               movq	%r8, 8(%rsp)
00fc 4c896c2410               movq	%r13, 16(%rsp)
0101 4c89742428               movq	%r14, 40(%rsp)
0106 4c895c2430               movq	%r11, 48(%rsp)
010b 4889442418               movq	%rax, 24(%rsp)
0110 488bf0                   movq	%rax, %rsi
0113 e8e8d4f5ff               callq	-666392
0118 0f1f840008030000         nopl	776(%rax,%rax)
0120 4c8b542430               movq	48(%rsp), %r10
0125 458b5a0c                 movl	12(%r10), %r11d
0129 4585db                   testl	%r11d, %r11d
012c 0f84df060000             je	1759
0132 4b8d34dc                 leaq	(%r12,%r11,8), %rsi
0136 4c8b542418               movq	24(%rsp), %r10
013b 498bea                   movq	%r10, %rbp
013e 90                       nop
013f e8bcd4f5ff               callq	-666436
0144 0f1f840034030001         nopl	16778036(%rax,%rax)
014c 488bd8                   movq	%rax, %rbx
014f 41807f4000               cmpb	$0, 64(%r15)
0154 0f852c030000             jne	812
015a 4c8bc3                   movq	%rbx, %r8
015d 4d8bd0                   movq	%r8, %r10
0160 49c1ea03                 shrq	$3, %r10
0164 44895528                 movl	%r10d, 40(%rbp)
0168 4c8b742410               movq	16(%rsp), %r14
016d 4d8bee                   movq	%r14, %r13
0170 49c1ed03                 shrq	$3, %r13
0174 488bdd                   movq	%rbp, %rbx
0177 48c1eb03                 shrq	$3, %rbx
017b 4c8bd5                   movq	%rbp, %r10
017e 4d8bd8                   movq	%r8, %r11
0181 4d33da                   xorq	%r10, %r11
0184 49c1eb15                 shrq	$21, %r11
0188 4d85db                   testq	%r11, %r11
018b 741f                     je	31
018d 4d85c0                   testq	%r8, %r8
0190 741a                     je	26
0192 49c1ea09                 shrq	$9, %r10
0196 48bf00008040bb7f0000     movabsq	$140442217742336, %rdi
01a0 4903fa                   addq	%r10, %rdi
01a3 803f02                   cmpb	$2, (%rdi)
01a6 0f85b9030000             jne	953
01ac 41807f4000               cmpb	$0, 64(%r15)
01b1 0f8506030000             jne	774
01b7 44896d2c                 movl	%r13d, 44(%rbp)
01bb 4d8bd6                   movq	%r14, %r10
01be 4c8bdd                   movq	%rbp, %r11
01c1 4d33d3                   xorq	%r11, %r10
01c4 49c1ea15                 shrq	$21, %r10
01c8 4d85d2                   testq	%r10, %r10
01cb 741a                     je	26
01cd 49c1eb09                 shrq	$9, %r11
01d1 48bf00008040bb7f0000     movabsq	$140442217742336, %rdi
01db 4903fb                   addq	%r11, %rdi
01de 803f02                   cmpb	$2, (%rdi)
01e1 0f8530030000             jne	816
01e7 458b5624                 movl	36(%r14), %r10d
01eb 41ffc2                   incl	%r10d
01ee 44895524                 movl	%r10d, 36(%rbp)
01f2 41807f4000               cmpb	$0, 64(%r15)
01f7 0f85f7020000             jne	759
01fd 418bc5                   movl	%r13d, %eax
0200 4c8b742428               movq	40(%rsp), %r14
0205 f0                       lock
0206 410fb11e                 cmpxchgl	%ebx, (%r14)
020a 0f94c3                   sete	%bl
020d 0fb6db                   movzbl	%bl, %ebx
0210 85db                     testl	%ebx, %ebx
0212 742c                     je	44
0214 4c8bd5                   movq	%rbp, %r10
0217 4d8bde                   movq	%r14, %r11
021a 4d33d3                   xorq	%r11, %r10
021d 49c1ea15                 shrq	$21, %r10
0221 4d85d2                   testq	%r10, %r10
0224 741a                     je	26
0226 49c1eb09                 shrq	$9, %r11
022a 48bf00008040bb7f0000     movabsq	$140442217742336, %rdi
0234 4903fb                   addq	%r11, %rdi
0237 803f02                   cmpb	$2, (%rdi)
023a 0f8573030000             jne	883
0240 4d8b9758040000           movq	1112(%r15), %r10
0247 418502                   testl	%eax, (%r10)
024a 85db                     testl	%ebx, %ebx
024c 7413                     je	19
024e 4883c460                 addq	$96, %rsp
0252 5d                       popq	%rbp
0253 493ba750040000           cmpq	1104(%r15), %rsp
025a 0f873f070000             ja	1855
0260 c3                       retq
0261 458b16                   movl	(%r14), %r10d
0264 4585d2                   testl	%r10d, %r10d
0267 0f848b060000             je	1675
026d 4f8d2cd4                 leaq	(%r12,%r10,8), %r13
0271 4c8b442408               movq	8(%rsp), %r8
0276 4c8b5c2430               movq	48(%rsp), %r11
027b e910feffff               jmp	-496
0280 4833ff                   xorq	%rdi, %rdi
0283 4c8b9ea0000000           movq	160(%rsi), %r11
028a 498bd3                   movq	%r11, %rdx
028d 48c1e226                 shlq	$38, %rdx
0291 0f8921000000             jns	33
0297 f3480fb8d2               popcntq	%rdx, %rdx
029c 488b5e28                 movq	40(%rsi), %rbx
02a0 483b04d3                 cmpq	(%rbx,%rdx,8), %rax
02a4 7415                     je	21
02a6 490fbae31a               btq	$26, %r11
02ab 730b                     jae	11
02ad 49c1cb19                 rorq	$25, %r11
02b1 e84184f8ff               callq	-490431
02b6 eb03                     jmp	3
02b8 48ffc7                   incq	%rdi
02bb 4885ff                   testq	%rdi, %rdi
02be 0f84bcfdffff             je	-580
02c4 4181f978e80000           cmpl	$59512, %r9d
02cb 0f858f050000             jne	1423
02d1 4d8bd0                   movq	%r8, %r10
02d4 4c89542440               movq	%r10, 64(%rsp)
02d9 498bea                   movq	%r10, %rbp
02dc 48c1ed03                 shrq	$3, %rbp
02e0 458b5524                 movl	36(%r13), %r10d
02e4 4183fafe                 cmpl	$-2, %r10d
02e8 0f84d0050000             je	1488
02ee 41ffc2                   incl	%r10d
02f1 4183fa04                 cmpl	$4, %r10d
02f5 0f8dd9050000             jge	1497
02fb 498b87b8010000           movq	440(%r15), %rax
0302 4c8bd0                   movq	%rax, %r10
0305 4983c230                 addq	$48, %r10
0309 4d3b97c8010000           cmpq	456(%r15), %r10
0310 0f83c7040000             jae	1223
0316 4d8997b8010000           movq	%r10, 440(%r15)
031d 410f188200010000         prefetchnta	256(%r10)
0325 48c70001000000           movq	$1, (%rax)
032c c74008a8620001           movl	$16802472, 8(%rax)
0333 4489600c                 movl	%r12d, 12(%rax)
0337 4c896010                 movq	%r12, 16(%rax)
033b 4c896018                 movq	%r12, 24(%rax)
033f 4c896020                 movq	%r12, 32(%rax)
0343 4c896028                 movq	%r12, 40(%rax)
0347 4c89442408               movq	%r8, 8(%rsp)
034c 4c896c2410               movq	%r13, 16(%rsp)
0351 4c89742430               movq	%r14, 48(%rsp)
0356 896c2438                 movl	%ebp, 56(%rsp)
035a 4889442418               movq	%rax, 24(%rsp)
035f 488bf0                   movq	%rax, %rsi
0362 90                       nop
0363 e898d2f5ff               callq	-666984
0368 0f1f840058050003         nopl	50333016(%rax,%rax)
0370 41807f4000               cmpb	$0, 64(%r15)
0375 0f85ba020000             jne	698
037b 4c8b6c2418               movq	24(%rsp), %r13
0380 8b6c2438                 movl	56(%rsp), %ebp
0384 41896d28                 movl	%ebp, 40(%r13)
0388 4c8b5c2410               movq	16(%rsp), %r11
038d 498bc3                   movq	%r11, %rax
0390 48c1e803                 shrq	$3, %rax
0394 498bdd                   movq	%r13, %rbx
0397 48c1eb03                 shrq	$3, %rbx
039b 4d8bd5                   movq	%r13, %r10
039e 4c8b442440               movq	64(%rsp), %r8
03a3 4d33c2                   xorq	%r10, %r8
03a6 49c1e815                 shrq	$21, %r8
03aa 4d85c0                   testq	%r8, %r8
03ad 741a                     je	26
03af 49c1ea09                 shrq	$9, %r10
03b3 48bf00008040bb7f0000     movabsq	$140442217742336, %rdi
03bd 4903fa                   addq	%r10, %rdi
03c0 803f02                   cmpb	$2, (%rdi)
03c3 0f8502030000             jne	770
03c9 41807f4000               cmpb	$0, 64(%r15)
03ce 0f859d020000             jne	669
03d4 4189452c                 movl	%eax, 44(%r13)
03d8 4d8bd3                   movq	%r11, %r10
03db 4d8bc5                   movq	%r13, %r8
03de 4d33d0                   xorq	%r8, %r10
03e1 49c1ea15                 shrq	$21, %r10
03e5 4d85d2                   testq	%r10, %r10
03e8 741a                     je	26
03ea 49c1e809                 shrq	$9, %r8
03ee 48bf00008040bb7f0000     movabsq	$140442217742336, %rdi
03f8 4903f8                   addq	%r8, %rdi
03fb 803f02                   cmpb	$2, (%rdi)
03fe 0f8529030000             jne	809
0404 458b5324                 movl	36(%r11), %r10d
0408 41ffc2                   incl	%r10d
040b 45895524                 movl	%r10d, 36(%r13)
040f 41807f4000               cmpb	$0, 64(%r15)
0414 0f858e020000             jne	654
041a 4c8b742430               movq	48(%rsp), %r14
041f f0                       lock
0420 410fb11e                 cmpxchgl	%ebx, (%r14)
0424 0f94c3                   sete	%bl
0427 0fb6db                   movzbl	%bl, %ebx
042a 85db                     testl	%ebx, %ebx
042c 742c                     je	44
042e 4d8bd5                   movq	%r13, %r10
0431 4d8bde                   movq	%r14, %r11
0434 4d33d3                   xorq	%r11, %r10
0437 49c1ea15                 shrq	$21, %r10
043b 4d85d2                   testq	%r10, %r10
043e 741a                     je	26
0440 49c1eb09                 shrq	$9, %r11
0444 48bf00008040bb7f0000     movabsq	$140442217742336, %rdi
044e 4903fb                   addq	%r11, %rdi
0451 803f02                   cmpb	$2, (%rdi)
0454 0f8535030000             jne	821
045a 4d8b9758040000           movq	1112(%r15), %r10
0461 418502                   testl	%eax, (%r10)
0464 85db                     testl	%ebx, %ebx
0466 0f85e2fdffff             jne	-542
046c 458b16                   movl	(%r14), %r10d
046f 4585d2                   testl	%r10d, %r10d
0472 0f8480040000             je	1152
0478 4f8d2cd4                 leaq	(%r12,%r10,8), %r13
047c 4c8b442408               movq	8(%rsp), %r8
0481 e95afeffff               jmp	-422
0486 448b5d28                 movl	40(%rbp), %r11d
048a 4585db                   testl	%r11d, %r11d
048d 0f84c7fcffff             je	-825
0493 4d8b5728                 movq	40(%r15), %r10
0497 498bfb                   movq	%r11, %rdi
049a 48c1e703                 shlq	$3, %rdi
049e 4d85d2                   testq	%r10, %r10
04a1 0f84dd030000             je	989
04a7 4d8b5f38                 movq	56(%r15), %r11
04ab 4b897c13f8               movq	%rdi, -8(%r11,%r10)
04b0 4983c2f8                 addq	$-8, %r10
04b4 4d895728                 movq	%r10, 40(%r15)
04b8 e99dfcffff               jmp	-867
04bd 448b5d2c                 movl	44(%rbp), %r11d
04c1 4585db                   testl	%r11d, %r11d
04c4 0f84edfcffff             je	-787
04ca 4d8b5728                 movq	40(%r15), %r10
04ce 498bfb                   movq	%r11, %rdi
04d1 48c1e703                 shlq	$3, %rdi
04d5 4d85d2                   testq	%r10, %r10
04d8 0f84c3030000             je	963
04de 4d8b5f38                 movq	56(%r15), %r11
04e2 4b897c13f8               movq	%rdi, -8(%r11,%r10)
04e7 4983c2f8                 addq	$-8, %r10
04eb 4d895728                 movq	%r10, 40(%r15)
04ef e9c3fcffff               jmp	-829
04f4 4d8b5728                 movq	40(%r15), %r10
04f8 4d85d2                   testq	%r10, %r10
04fb 0f8423030000             je	803
0501 4d8b5f38                 movq	56(%r15), %r11
0505 4f897413f8               movq	%r14, -8(%r11,%r10)
050a 4983c2f8                 addq	$-8, %r10
050e 4d895728                 movq	%r10, 40(%r15)
0512 e9e6fcffff               jmp	-794
0517 4d8b5748                 movq	72(%r15), %r10
051b 4d8b5f58                 movq	88(%r15), %r11
051f f0                       lock
0520 834424c000               addl	$0, -64(%rsp)
0525 803f00                   cmpb	$0, (%rdi)
0528 0f84b9fcffff             je	-839
052e 448827                   movb	%r12b, (%rdi)
0531 4d85d2                   testq	%r10, %r10
0534 751d                     jne	29
0536 498bf7                   movq	%r15, %rsi
0539 49ba9096bc55bb7f0000     movabsq	$140442574034576, %r10
0543 41ffd2                   callq	*%r10
0546 0f1f840000000000         nopl	(%rax,%rax)
054e e994fcffff               jmp	-876
0553 4b897c13f8               movq	%rdi, -8(%r11,%r10)
0558 4983c2f8                 addq	$-8, %r10
055c 4d895748                 movq	%r10, 72(%r15)
0560 e982fcffff               jmp	-894
0565 4d8b5758                 movq	88(%r15), %r10
0569 4d8b5f48                 movq	72(%r15), %r11
056d f0                       lock
056e 834424c000               addl	$0, -64(%rsp)
0573 803f00                   cmpb	$0, (%rdi)
0576 0f8430fcffff             je	-976
057c 448827                   movb	%r12b, (%rdi)
057f 4d85db                   testq	%r11, %r11
0582 751d                     jne	29
0584 498bf7                   movq	%r15, %rsi
0587 49ba9096bc55bb7f0000     movabsq	$140442574034576, %r10
0591 41ffd2                   callq	*%r10
0594 0f1f840000000000         nopl	(%rax,%rax)
059c e90bfcffff               jmp	-1013
05a1 4b897c1af8               movq	%rdi, -8(%r10,%r11)
05a6 4983c3f8                 addq	$-8, %r11
05aa 4d895f48                 movq	%r11, 72(%r15)
05ae e9f9fbffff               jmp	-1031
05b3 4d8b5748                 movq	72(%r15), %r10
05b7 4d8b5f58                 movq	88(%r15), %r11
05bb f0                       lock
05bc 834424c000               addl	$0, -64(%rsp)
05c1 803f00                   cmpb	$0, (%rdi)
05c4 0f8476fcffff             je	-906
05ca 448827                   movb	%r12b, (%rdi)
05cd 4d85d2                   testq	%r10, %r10
05d0 751d                     jne	29
05d2 498bf7                   movq	%r15, %rsi
05d5 49ba9096bc55bb7f0000     movabsq	$140442574034576, %r10
05df 41ffd2                   callq	*%r10
05e2 0f1f840000000000         nopl	(%rax,%rax)
05ea e951fcffff               jmp	-943
05ef 4b897c13f8               movq	%rdi, -8(%r11,%r10)
05f4 4983c2f8                 addq	$-8, %r10
05f8 4d895748                 movq	%r10, 72(%r15)
05fc e93ffcffff               jmp	-961
0601 4c895c2430               movq	%r11, 48(%rsp)
0606 4c89742428               movq	%r14, 40(%rsp)
060b 4c896c2410               movq	%r13, 16(%rsp)
0610 4c89442408               movq	%r8, 8(%rsp)
0615 48bea86200e4ba7f0000     movabsq	$140440665875112, %rsi
061f 488b2c24                 movq	(%rsp), %rbp
0623 e858b1f9ff               callq	-413352
0628 0f1f840018080005         nopl	83888152(%rax,%rax)
0630 e9d6faffff               jmp	-1322
0635 4c8b6c2418               movq	24(%rsp), %r13
063a 458b5d28                 movl	40(%r13), %r11d
063e 4585db                   testl	%r11d, %r11d
0641 0f8439fdffff             je	-711
0647 4d8b5728                 movq	40(%r15), %r10
064b 498bfb                   movq	%r11, %rdi
064e 48c1e703                 shlq	$3, %rdi
0652 4d85d2                   testq	%r10, %r10
0655 0f84db020000             je	731
065b 4d8b5f38                 movq	56(%r15), %r11
065f 4b897c13f8               movq	%rdi, -8(%r11,%r10)
0664 4983c2f8                 addq	$-8, %r10
0668 4d895728                 movq	%r10, 40(%r15)
066c e90ffdffff               jmp	-753
0671 458b552c                 movl	44(%r13), %r10d
0675 4585d2                   testl	%r10d, %r10d
0678 0f8456fdffff             je	-682
067e 4d8b4728                 movq	40(%r15), %r8
0682 498bfa                   movq	%r10, %rdi
0685 48c1e703                 shlq	$3, %rdi
0689 4d85c0                   testq	%r8, %r8
068c 0f84c1020000             je	705
0692 4d8b5738                 movq	56(%r15), %r10
0696 4b897c02f8               movq	%rdi, -8(%r10,%r8)
069b 4983c0f8                 addq	$-8, %r8
069f 4d894728                 movq	%r8, 40(%r15)
06a3 e92cfdffff               jmp	-724
06a8 4d8b5728                 movq	40(%r15), %r10
06ac 4d85d2                   testq	%r10, %r10
06af 0f845b020000             je	603
06b5 4d8b4738                 movq	56(%r15), %r8
06b9 4f895c10f8               movq	%r11, -8(%r8,%r10)
06be 4983c2f8                 addq	$-8, %r10
06c2 4d895728                 movq	%r10, 40(%r15)
06c6 e94ffdffff               jmp	-689
06cb 4d8b5758                 movq	88(%r15), %r10
06cf 4d8b4748                 movq	72(%r15), %r8
06d3 f0                       lock
06d4 834424c000               addl	$0, -64(%rsp)
06d9 803f00                   cmpb	$0, (%rdi)
06dc 0f84e7fcffff             je	-793
06e2 448827                   movb	%r12b, (%rdi)
06e5 4d85c0                   testq	%r8, %r8
06e8 7531                     jne	49
06ea 89442410                 movl	%eax, 16(%rsp)
06ee 4d8bf5                   movq	%r13, %r14
06f1 4d8beb                   movq	%r11, %r13
06f4 498bf7                   movq	%r15, %rsi
06f7 49ba9096bc55bb7f0000     movabsq	$140442574034576, %r10
0701 41ffd2                   callq	*%r10
0704 0f1f840000000000         nopl	(%rax,%rax)
070c 4d8bdd                   movq	%r13, %r11
070f 4d8bee                   movq	%r14, %r13
0712 8b442410                 movl	16(%rsp), %eax
0716 e9aefcffff               jmp	-850
071b 4b897c02f8               movq	%rdi, -8(%r10,%r8)
0720 4983c0f8                 addq	$-8, %r8
0724 4d894748                 movq	%r8, 72(%r15)
0728 e99cfcffff               jmp	-868
072d 4d8b5748                 movq	72(%r15), %r10
0731 4d8b4758                 movq	88(%r15), %r8
0735 f0                       lock
0736 834424c000               addl	$0, -64(%rsp)
073b 803f00                   cmpb	$0, (%rdi)
073e 0f84c0fcffff             je	-832
0744 448827                   movb	%r12b, (%rdi)
0747 4d85d2                   testq	%r10, %r10
074a 7531                     jne	49
074c 89442410                 movl	%eax, 16(%rsp)
0750 4d8bf5                   movq	%r13, %r14
0753 4d8beb                   movq	%r11, %r13
0756 498bf7                   movq	%r15, %rsi
0759 49ba9096bc55bb7f0000     movabsq	$140442574034576, %r10
0763 41ffd2                   callq	*%r10
0766 0f1f840000000000         nopl	(%rax,%rax)
076e 4d8bdd                   movq	%r13, %r11
0771 4d8bee                   movq	%r14, %r13
0774 8b442410                 movl	16(%rsp), %eax
0778 e987fcffff               jmp	-889
077d 4b897c10f8               movq	%rdi, -8(%r8,%r10)
0782 4983c2f8                 addq	$-8, %r10
0786 4d895748                 movq	%r10, 72(%r15)
078a e975fcffff               jmp	-907
078f 4d8b5748                 movq	72(%r15), %r10
0793 4d8b5f58                 movq	88(%r15), %r11
0797 f0                       lock
0798 834424c000               addl	$0, -64(%rsp)
079d 803f00                   cmpb	$0, (%rdi)
07a0 0f84b4fcffff             je	-844
07a6 448827                   movb	%r12b, (%rdi)
07a9 4d85d2                   testq	%r10, %r10
07ac 751d                     jne	29
07ae 498bf7                   movq	%r15, %rsi
07b1 49ba9096bc55bb7f0000     movabsq	$140442574034576, %r10
07bb 41ffd2                   callq	*%r10
07be 0f1f840000000000         nopl	(%rax,%rax)
07c6 e98ffcffff               jmp	-881
07cb 4b897c13f8               movq	%rdi, -8(%r11,%r10)
07d0 4983c2f8                 addq	$-8, %r10
07d4 4d895748                 movq	%r10, 72(%r15)
07d8 e97dfcffff               jmp	-899
07dd 896c2438                 movl	%ebp, 56(%rsp)
07e1 4c89742430               movq	%r14, 48(%rsp)
07e6 4c896c2410               movq	%r13, 16(%rsp)
07eb 4c89442408               movq	%r8, 8(%rsp)
07f0 48bea86200e4ba7f0000     movabsq	$140440665875112, %rsi
07fa 488b2c24                 movq	(%rsp), %rbp
07fe 90                       nop
07ff e87caff9ff               callq	-413828
0804 0f1f8400f4090006         nopl	100665844(%rax,%rax)
080c e949fbffff               jmp	-1207
0811 bef6ffffff               movl	$4294967286, %esi
0816 90                       nop
0817 e86429f6ff               callq	-644764
081c 0f1f84000c0a0007         nopl	117443084(%rax,%rax)
0824 488b7c2410               movq	16(%rsp), %rdi
0829 498bf7                   movq	%r15, %rsi
082c 49ba7096bc55bb7f0000     movabsq	$140442574034544, %r10
0836 41ffd2                   callq	*%r10
0839 0f1f840000000000         nopl	(%rax,%rax)
0841 e9b7f9ffff               jmp	-1609
0846 be5cffffff               movl	$4294967132, %esi
084b 488b2c24                 movq	(%rsp), %rbp
084f 48891424                 movq	%rdx, (%rsp)
0853 e82829f6ff               callq	-644824
0858 0f1f8400480a0008         nopl	134220360(%rax,%rax)
0860 be76ffffff               movl	$4294967158, %esi
0865 488b2c24                 movq	(%rsp), %rbp
0869 4c890424                 movq	%r8, (%rsp)
086d 448954240c               movl	%r10d, 12(%rsp)
0872 4489542410               movl	%r10d, 16(%rsp)
0877 e80429f6ff               callq	-644860
087c 0f1f84006c0a0009         nopl	150997612(%rax,%rax)
0884 498bf7                   movq	%r15, %rsi
0887 49ba7096bc55bb7f0000     movabsq	$140442574034544, %r10
0891 41ffd2                   callq	*%r10
0894 0f1f840000000000         nopl	(%rax,%rax)
089c e9b9f8ffff               jmp	-1863
08a1 498bf7                   movq	%r15, %rsi
08a4 49ba7096bc55bb7f0000     movabsq	$140442574034544, %r10
08ae 41ffd2                   callq	*%r10
08b1 0f1f840000000000         nopl	(%rax,%rax)
08b9 e9f9f8ffff               jmp	-1799
08be be45ffffff               movl	$4294967109, %esi
08c3 418bea                   movl	%r10d, %ebp
08c6 90                       nop
08c7 e8b428f6ff               callq	-644940
08cc 0f1f8400bc0a000a         nopl	167774908(%rax,%rax)
08d4 be45ffffff               movl	$4294967109, %esi
08d9 488b2c24                 movq	(%rsp), %rbp
08dd 4c890424                 movq	%r8, (%rsp)
08e1 4c896c2410               movq	%r13, 16(%rsp)
08e6 448954241c               movl	%r10d, 28(%rsp)
08eb e89028f6ff               callq	-644976
08f0 0f1f8400e00a000b         nopl	184552160(%rax,%rax)
08f8 be5cffffff               movl	$4294967132, %esi
08fd 488b2c24                 movq	(%rsp), %rbp
0901 6690                     nop
0903 e87828f6ff               callq	-645000
0908 0f1f8400f80a000c         nopl	201329400(%rax,%rax)
0910 448bf0                   movl	%eax, %r14d
0913 498bfb                   movq	%r11, %rdi
0916 498bf7                   movq	%r15, %rsi
0919 49ba7096bc55bb7f0000     movabsq	$140442574034544, %r10
0923 41ffd2                   callq	*%r10
0926 0f1f840000000000         nopl	(%rax,%rax)
092e 418bc6                   movl	%r14d, %eax
0931 e9e4faffff               jmp	-1308
0936 498bf7                   movq	%r15, %rsi
0939 49ba7096bc55bb7f0000     movabsq	$140442574034544, %r10
0943 41ffd2                   callq	*%r10
0946 0f1f840000000000         nopl	(%rax,%rax)
094e e92dfaffff               jmp	-1491
0953 89442410                 movl	%eax, 16(%rsp)
0957 4d8bf5                   movq	%r13, %r14
095a 4d8beb                   movq	%r11, %r13
095d 498bf7                   movq	%r15, %rsi
0960 49ba7096bc55bb7f0000     movabsq	$140442574034544, %r10
096a 41ffd2                   callq	*%r10
096d 0f1f840000000000         nopl	(%rax,%rax)
0975 4d8bdd                   movq	%r13, %r11
0978 4d8bee                   movq	%r14, %r13
097b 8b442410                 movl	16(%rsp), %eax
097f e950faffff               jmp	-1456
0984 eb00                     jmp	0
0986 488bf0                   movq	%rax, %rsi
0989 eb0a                     jmp	10
098b eb00                     jmp	0
098d 488bf0                   movq	%rax, %rsi
0990 eb03                     jmp	3
0992 488bf0                   movq	%rax, %rsi
0995 4883c460                 addq	$96, %rsp
0999 5d                       popq	%rbp
099a e961e4f9ff               jmp	-400287
099f 49bad30f8f44bb7f0000     movabsq	$140442285838291, %r10
09a9 4d899768040000           movq	%r10, 1128(%r15)
09b0 e9cb38f6ff               jmp	-640821
09b5 e8662df4ff               callq	-774810
09ba e97bf6ffff               jmp	-2437
09bf f4                       hlt
