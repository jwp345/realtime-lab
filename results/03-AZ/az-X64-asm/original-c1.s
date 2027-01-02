0000 448b5608                 movl	8(%rsi), %r10d
0004 49bb00000033247f0000     movabsq	$139793451188224, %r11
000e 4d03d3                   addq	%r11, %r10
0011 4c3bd0                   cmpq	%rax, %r10
0014 0f85a678eeff             jne	-1148762
001a 660f1f440000             nopw	(%rax,%rax)
0020 89842400c0feff           movl	%eax, -81920(%rsp)
0027 55                       pushq	%rbp
0028 4881ece0000000           subq	$224, %rsp
002f 90                       nop
0030 41817f2000000000         cmpl	$0, 32(%r15)
0038 7405                     je	5
003a e8a1dcecff               callq	-1254239
003f 4889b42490000000         movq	%rsi, 144(%rsp)
0047 4889942498000000         movq	%rdx, 152(%rsp)
004f 90                       nop
0050 4885f6                   testq	%rsi, %rsi
0053 0f8429000000             je	41
0059 48b900600034247f0000     movabsq	$139793467990016, %rcx
0063 8b4608                   movl	8(%rsi), %eax
0066 49ba00000033247f0000     movabsq	$139793451188224, %r10
0070 4903c2                   addq	%r10, %rax
0073 483b4848                 cmpq	72(%rax), %rcx
0077 0f8505000000             jne	5
007d e905000000               jmp	5
0082 4833ff                   xorq	%rdi, %rdi
0085 eb07                     jmp	7
0087 48c7c701000000           movq	$1, %rdi
008e 85ff                     testl	%edi, %edi
0090 0f8526000000             jne	38
0096 48bf805ea11507000000     movabsq	$30427668096, %rdi
00a0 488bd6                   movq	%rsi, %rdx
00a3 488bf7                   movq	%rdi, %rsi
00a6 90                       nop
00a7 e8147beeff               callq	-1148140
00ac 0f1f8400dc020000         nopl	732(%rax,%rax)
00b4 488bb42490000000         movq	144(%rsp), %rsi
00bc 48c7c224000000           movq	$36, %rdx
00c3 8b3c16                   movl	(%rsi,%rdx), %edi
00c6 48c1e703                 shlq	$3, %rdi
00ca 488bde                   movq	%rsi, %rbx
00cd 48c7c00c000000           movq	$12, %rax
00d4 483bd0                   cmpq	%rax, %rdx
00d7 0f8516000000             jne	22
00dd 4885db                   testq	%rbx, %rbx
00e0 0f840d000000             je	13
00e6 410fbe5740               movsbl	64(%r15), %edx
00eb 85d2                     testl	%edx, %edx
00ed 0f85ae040000             jne	1198
00f3 4885ff                   testq	%rdi, %rdi
00f6 0f8429000000             je	41
00fc 48b8a8620034247f0000     movabsq	$139793467990696, %rax
0106 8b5f08                   movl	8(%rdi), %ebx
0109 49ba00000033247f0000     movabsq	$139793451188224, %r10
0113 4903da                   addq	%r10, %rbx
0116 483b4340                 cmpq	64(%rbx), %rax
011a 0f8599040000             jne	1177
0120 e900000000               jmp	0
0125 4889bc24a0000000         movq	%rdi, 160(%rsp)
012d 4885ff                   testq	%rdi, %rdi
0130 0f84c9030000             je	969
0136 8b5724                   movl	36(%rdi), %edx
0139 83fafe                   cmpl	$-2, %edx
013c 0f84bd030000             je	957
0142 ffc2                     incl	%edx
0144 83fa04                   cmpl	$4, %edx
0147 0f8c9f000000             jl	159
014d 83ea04                   subl	$4, %edx
0150 488bf2                   movq	%rdx, %rsi
0153 ba1e000000               movl	$30, %edx
0158 0f1f8000000000           nopl	(%rax)
015f e85c80eeff               callq	-1146788
0164 0f1f840094030001         nopl	16778132(%rax,%rax)
016c 898424a8000000           movl	%eax, 168(%rsp)
0173 0f1f4000                 nopl	(%rax)
0177 e84480eeff               callq	-1146812
017c 0f1f8400ac030002         nopl	33555372(%rax,%rax)
0184 8b8c24a8000000           movl	168(%rsp), %ecx
018b ba01000000               movl	$1, %edx
0190 d3e2                     shll	%cl, %edx
0192 488bf0                   movq	%rax, %rsi
0195 48b8ffffffffffffffff     movabsq	$-1, %rax
019f e81c7deeff               callq	-1147620
01a4 0f1f8400d4030003         nopl	50332628(%rax,%rax)
01ac 85c0                     testl	%eax, %eax
01ae ba00000000               movl	$0, %edx
01b3 7405                     je	5
01b5 ba01000000               movl	$1, %edx
01ba 85c0                     testl	%eax, %eax
01bc 488bbc24a0000000         movq	160(%rsp), %rdi
01c4 0f850d000000             jne	13
01ca 488b9c24a0000000         movq	160(%rsp), %rbx
01d2 e90d000000               jmp	13
01d7 8b772c                   movl	44(%rdi), %esi
01da 48c1e603                 shlq	$3, %rsi
01de 488bdf                   movq	%rdi, %rbx
01e1 488bfe                   movq	%rsi, %rdi
01e4 4c8bc7                   movq	%rdi, %r8
01e7 e90b000000               jmp	11
01ec 488bdf                   movq	%rdi, %rbx
01ef 4c8bc3                   movq	%rbx, %r8
01f2 ba00000000               movl	$0, %edx
01f7 4c8b8c2498000000         movq	152(%rsp), %r9
01ff 4d85c9                   testq	%r9, %r9
0202 899424ac000000           movl	%edx, 172(%rsp)
0209 0f848a000000             je	138
020f 48baa8620034247f0000     movabsq	$139793467990696, %rdx
0219 498b87b8010000           movq	440(%r15), %rax
0220 488d7830                 leaq	48(%rax), %rdi
0224 493bbfc8010000           cmpq	456(%r15), %rdi
022b 0f8796030000             ja	918
0231 4989bfb8010000           movq	%rdi, 440(%r15)
0238 48c70001000000           movq	$1, (%rax)
023f 488bca                   movq	%rdx, %rcx
0242 49ba00000033247f0000     movabsq	$139793451188224, %r10
024c 492bca                   subq	%r10, %rcx
024f 894808                   movl	%ecx, 8(%rax)
0252 4833c9                   xorq	%rcx, %rcx
0255 89480c                   movl	%ecx, 12(%rax)
0258 4833c9                   xorq	%rcx, %rcx
025b 48894810                 movq	%rcx, 16(%rax)
025f 48894818                 movq	%rcx, 24(%rax)
0263 48894820                 movq	%rcx, 32(%rax)
0267 48894828                 movq	%rcx, 40(%rax)
026b 498bd0                   movq	%r8, %rdx
026e 498bc9                   movq	%r9, %rcx
0271 488bf0                   movq	%rax, %rsi
0274 48898424b0000000         movq	%rax, 176(%rsp)
027c 666690                   nop
027f e83c79eeff               callq	-1148612
0284 0f1f8400b4040004         nopl	67110068(%rax,%rax)
028c 488b8424b0000000         movq	176(%rsp), %rax
0294 e983000000               jmp	131
0299 48baa8620034247f0000     movabsq	$139793467990696, %rdx
02a3 498b87b8010000           movq	440(%r15), %rax
02aa 488d7830                 leaq	48(%rax), %rdi
02ae 493bbfc8010000           cmpq	456(%r15), %rdi
02b5 0f8719030000             ja	793
02bb 4989bfb8010000           movq	%rdi, 440(%r15)
02c2 48c70001000000           movq	$1, (%rax)
02c9 488bca                   movq	%rdx, %rcx
02cc 49ba00000033247f0000     movabsq	$139793451188224, %r10
02d6 492bca                   subq	%r10, %rcx
02d9 894808                   movl	%ecx, 8(%rax)
02dc 4833c9                   xorq	%rcx, %rcx
02df 89480c                   movl	%ecx, 12(%rax)
02e2 4833c9                   xorq	%rcx, %rcx
02e5 48894810                 movq	%rcx, 16(%rax)
02e9 48894818                 movq	%rcx, 24(%rax)
02ed 48894820                 movq	%rcx, 32(%rax)
02f1 48894828                 movq	%rcx, 40(%rax)
02f5 498bd0                   movq	%r8, %rdx
02f8 488bf0                   movq	%rax, %rsi
02fb 48898424b8000000         movq	%rax, 184(%rsp)
0303 0f1f4000                 nopl	(%rax)
0307 e8b478eeff               callq	-1148748
030c 0f1f84003c050005         nopl	83887420(%rax,%rax)
0314 488b8424b8000000         movq	184(%rsp), %rax
031c 488bb42490000000         movq	144(%rsp), %rsi
0324 4885f6                   testq	%rsi, %rsi
0327 0f8429000000             je	41
032d 48b900600034247f0000     movabsq	$139793467990016, %rcx
0337 8b5e08                   movl	8(%rsi), %ebx
033a 49ba00000033247f0000     movabsq	$139793451188224, %r10
0344 4903da                   addq	%r10, %rbx
0347 483b4b48                 cmpq	72(%rbx), %rcx
034b 0f8505000000             jne	5
0351 e905000000               jmp	5
0356 4833d2                   xorq	%rdx, %rdx
0359 eb07                     jmp	7
035b 48c7c201000000           movq	$1, %rdx
0362 85d2                     testl	%edx, %edx
0364 0f8532000000             jne	50
036a 48898424c0000000         movq	%rax, 192(%rsp)
0372 48bf805ea11507000000     movabsq	$30427668096, %rdi
037c 488bd6                   movq	%rsi, %rdx
037f 488bf7                   movq	%rdi, %rsi
0382 0f1f440000               nopl	(%rax,%rax)
0387 e83478eeff               callq	-1148876
038c 0f1f8400bc050006         nopl	100664764(%rax,%rax)
0394 488b8424c0000000         movq	192(%rsp), %rax
039c 4885c0                   testq	%rax, %rax
039f 0f8446000000             je	70
03a5 4885c0                   testq	%rax, %rax
03a8 0f8429000000             je	41
03ae 48bba8620034247f0000     movabsq	$139793467990696, %rbx
03b8 8b7808                   movl	8(%rax), %edi
03bb 49ba00000033247f0000     movabsq	$139793451188224, %r10
03c5 4903fa                   addq	%r10, %rdi
03c8 483b5f40                 cmpq	64(%rdi), %rbx
03cc 0f8505000000             jne	5
03d2 e905000000               jmp	5
03d7 4833d2                   xorq	%rdx, %rdx
03da eb07                     jmp	7
03dc 48c7c201000000           movq	$1, %rdx
03e3 85d2                     testl	%edx, %edx
03e5 0f842a010000             je	298
03eb 488bb42490000000         movq	144(%rsp), %rsi
03f3 48c7c224000000           movq	$36, %rdx
03fa 488d1416                 leaq	(%rsi,%rdx), %rdx
03fe 410fbe7f40               movsbl	64(%r15), %edi
0403 85ff                     testl	%edi, %edi
0405 0f85d6010000             jne	470
040b 488bd8                   movq	%rax, %rbx
040e 488b8424a0000000         movq	160(%rsp), %rax
0416 48c1e803                 shrq	$3, %rax
041a 4c8bd3                   movq	%rbx, %r10
041d 49c1ea03                 shrq	$3, %r10
0421 f0                       lock
0422 440fb112                 cmpxchgl	%r10d, (%rdx)
0426 bf01000000               movl	$1, %edi
042b 7405                     je	5
042d bf00000000               movl	$0, %edi
0432 488bc2                   movq	%rdx, %rax
0435 4833c3                   xorq	%rbx, %rax
0438 48c1e815                 shrq	$21, %rax
043c 4883f800                 cmpq	$0, %rax
0440 0f85b9010000             jne	441
0446 83e701                   andl	$1, %edi
0449 4d8b9758040000           movq	1112(%r15), %r10
0450 418502                   testl	%eax, (%r10)
0453 85ff                     testl	%edi, %edi
0455 0f84f5fbffff             je	-1035
045b 8b9424ac000000           movl	172(%rsp), %edx
0462 85d2                     testl	%edx, %edx
0464 0f847f000000             je	127
046a 4885f6                   testq	%rsi, %rsi
046d 0f8429000000             je	41
0473 48b800600034247f0000     movabsq	$139793467990016, %rax
047d 8b5e08                   movl	8(%rsi), %ebx
0480 49ba00000033247f0000     movabsq	$139793451188224, %r10
048a 4903da                   addq	%r10, %rbx
048d 483b4348                 cmpq	72(%rbx), %rax
0491 0f8505000000             jne	5
0497 e905000000               jmp	5
049c 4833d2                   xorq	%rdx, %rdx
049f eb07                     jmp	7
04a1 48c7c201000000           movq	$1, %rdx
04a8 85d2                     testl	%edx, %edx
04aa 0f852c000000             jne	44
04b0 48bfb868a11507000000     movabsq	$30427670712, %rdi
04ba 488bd6                   movq	%rsi, %rdx
04bd 488bf7                   movq	%rdi, %rsi
04c0 0f1f8000000000           nopl	(%rax)
04c7 e8f476eeff               callq	-1149196
04cc 0f1f8400fc060008         nopl	134219516(%rax,%rax)
04d4 488bb42490000000         movq	144(%rsp), %rsi
04dc 488d561c                 leaq	28(%rsi), %rdx
04e0 be01000000               movl	$1, %esi
04e5 f0                       lock
04e6 0fc132                   xaddl	%esi, (%rdx)
04e9 4881c4e0000000           addq	$224, %rsp
04f0 5d                       popq	%rbp
04f1 493ba750040000           cmpq	1104(%r15), %rsp
04f8 0f8719010000             ja	281
04fe c3                       retq
04ff 4881c4e0000000           addq	$224, %rsp
0506 5d                       popq	%rbp
0507 493ba750040000           cmpq	1104(%r15), %rsp
050e 0f8719010000             ja	281
0514 c3                       retq
0515 48898424c0000000         movq	%rax, 192(%rsp)
051d 48ba489d0633247f0000     movabsq	$139793451621704, %rdx
0527 498b87b8010000           movq	440(%r15), %rax
052e 488d7828                 leaq	40(%rax), %rdi
0532 493bbfc8010000           cmpq	456(%r15), %rdi
0539 0f8704010000             ja	260
053f 4989bfb8010000           movq	%rdi, 440(%r15)
0546 48c70001000000           movq	$1, (%rax)
054d 488bca                   movq	%rdx, %rcx
0550 49ba00000033247f0000     movabsq	$139793451188224, %r10
055a 492bca                   subq	%r10, %rcx
055d 894808                   movl	%ecx, 8(%rax)
0560 4833c9                   xorq	%rcx, %rcx
0563 89480c                   movl	%ecx, 12(%rax)
0566 4833c9                   xorq	%rcx, %rcx
0569 48894810                 movq	%rcx, 16(%rax)
056d 48894818                 movq	%rcx, 24(%rax)
0571 48894820                 movq	%rcx, 32(%rax)
0575 488bf0                   movq	%rax, %rsi
0578 48898424c8000000         movq	%rax, 200(%rsp)
0580 0f1f8000000000           nopl	(%rax)
0587 e83476eeff               callq	-1149388
058c 0f1f8400bc070009         nopl	150996924(%rax,%rax)
0594 488b8424c8000000         movq	200(%rsp), %rax
059c e9cc000000               jmp	204
05a1 4883ff00                 cmpq	$0, %rdi
05a5 0f8448fbffff             je	-1208
05ab 48893c24                 movq	%rdi, (%rsp)
05af e88cc8f9ff               callq	-407412
05b4 e93afbffff               jmp	-1222
05b9 48893c24                 movq	%rdi, (%rsp)
05bd e87e97f9ff               callq	-419970
05c2 e8796af9ff               callq	-431495
05c7 488bd2                   movq	%rdx, %rdx
05ca e87173f9ff               callq	-429199
05cf e997fcffff               jmp	-873
05d4 488bd2                   movq	%rdx, %rdx
05d7 e86473f9ff               callq	-429212
05dc e914fdffff               jmp	-748
05e1 8b3a                     movl	(%rdx), %edi
05e3 48c1e703                 shlq	$3, %rdi
05e7 4883ff00                 cmpq	$0, %rdi
05eb 0f841afeffff             je	-486
05f1 48893c24                 movq	%rdi, (%rsp)
05f5 e846c8f9ff               callq	-407482
05fa e90cfeffff               jmp	-500
05ff 4883fb00                 cmpq	$0, %rbx
0603 0f843dfeffff             je	-451
0609 48891424                 movq	%rdx, (%rsp)
060d e8aecff9ff               callq	-405586
0612 e92ffeffff               jmp	-465
0617 49bab16c9694247f0000     movabsq	$139795088436401, %r10
0621 4d899768040000           movq	%r10, 1128(%r15)
0628 e913e2eeff               jmp	-1121773
062d 49bac76c9694247f0000     movabsq	$139795088436423, %r10
0637 4d899768040000           movq	%r10, 1128(%r15)
063e e9fde1eeff               jmp	-1121795
0643 488bd2                   movq	%rdx, %rdx
0646 e8f572f9ff               callq	-429323
064b e925ffffff               jmp	-219
0650 498b8700050000           movq	1280(%r15), %rax
0657 49c7870005000000000000   movq	$0, 1280(%r15)
0662 49c7870805000000000000   movq	$0, 1288(%r15)
066d 4881c4e0000000           addq	$224, %rsp
0674 5d                       popq	%rbp
0675 e9c65af9ff               jmp	-435514
067a f4                       hlt
067b f4                       hlt
067c f4                       hlt
067d f4                       hlt
067e f4                       hlt
067f f4                       hlt
