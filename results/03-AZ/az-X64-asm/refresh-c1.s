0000 448b5608                 movl	8(%rsi), %r10d
0004 49bb00000027697f0000     movabsq	$140089602605056, %r11
000e 4d03d3                   addq	%r11, %r10
0011 4c3bd0                   cmpq	%rax, %r10
0014 0f856680eeff             jne	-1146778
001a 660f1f440000             nopw	(%rax,%rax)
0020 89842400c0feff           movl	%eax, -81920(%rsp)
0027 55                       pushq	%rbp
0028 4881ecf0000000           subq	$240, %rsp
002f 90                       nop
0030 41817f2000000000         cmpl	$0, 32(%r15)
0038 7405                     je	5
003a e861e4ecff               callq	-1252255
003f 4889b42490000000         movq	%rsi, 144(%rsp)
0047 48899424a0000000         movq	%rdx, 160(%rsp)
004f 48bf0000000000000000     movabsq	$0, %rdi
0059 0f1f8000000000           nopl	(%rax)
0060 4889bc2498000000         movq	%rdi, 152(%rsp)
0068 4885f6                   testq	%rsi, %rsi
006b 0f8429000000             je	41
0071 49b800600028697f0000     movabsq	$140089619406848, %r8
007b 8b4e08                   movl	8(%rsi), %ecx
007e 49ba00000027697f0000     movabsq	$140089602605056, %r10
0088 4903ca                   addq	%r10, %rcx
008b 4c3b4148                 cmpq	72(%rcx), %r8
008f 0f8505000000             jne	5
0095 e905000000               jmp	5
009a 4833db                   xorq	%rbx, %rbx
009d eb07                     jmp	7
009f 48c7c301000000           movq	$1, %rbx
00a6 85db                     testl	%ebx, %ebx
00a8 0f8526000000             jne	38
00ae 48bb488aa11507000000     movabsq	$30427679304, %rbx
00b8 488bd6                   movq	%rsi, %rdx
00bb 488bf3                   movq	%rbx, %rsi
00be 90                       nop
00bf e8bc82eeff               callq	-1146180
00c4 0f1f840034030000         nopl	820(%rax,%rax)
00cc 488bb42490000000         movq	144(%rsp), %rsi
00d4 48c7c224000000           movq	$36, %rdx
00db 8b3c16                   movl	(%rsi,%rdx), %edi
00de 48c1e703                 shlq	$3, %rdi
00e2 488bde                   movq	%rsi, %rbx
00e5 48c7c00c000000           movq	$12, %rax
00ec 483bd0                   cmpq	%rax, %rdx
00ef 0f8516000000             jne	22
00f5 4885db                   testq	%rbx, %rbx
00f8 0f840d000000             je	13
00fe 410fbe5740               movsbl	64(%r15), %edx
0103 85d2                     testl	%edx, %edx
0105 0f8596060000             jne	1686
010b 4885ff                   testq	%rdi, %rdi
010e 0f8429000000             je	41
0114 48b8a8620028697f0000     movabsq	$140089619407528, %rax
011e 8b5f08                   movl	8(%rdi), %ebx
0121 49ba00000027697f0000     movabsq	$140089602605056, %r10
012b 4903da                   addq	%r10, %rbx
012e 483b4340                 cmpq	64(%rbx), %rax
0132 0f8581060000             jne	1665
0138 e900000000               jmp	0
013d 4889bc24a8000000         movq	%rdi, 168(%rsp)
0145 4885ff                   testq	%rdi, %rdi
0148 0f84b1050000             je	1457
014e 8b5724                   movl	36(%rdi), %edx
0151 83fafe                   cmpl	$-2, %edx
0154 0f84a5050000             je	1445
015a ffc2                     incl	%edx
015c 83fa04                   cmpl	$4, %edx
015f 0f8c9c000000             jl	156
0165 83ea04                   subl	$4, %edx
0168 488bf2                   movq	%rdx, %rsi
016b ba1e000000               movl	$30, %edx
0170 0f1f8000000000           nopl	(%rax)
0177 e80488eeff               callq	-1144828
017c 0f1f8400ec030001         nopl	16778220(%rax,%rax)
0184 898424b0000000           movl	%eax, 176(%rsp)
018b 0f1f4000                 nopl	(%rax)
018f e8ec87eeff               callq	-1144852
0194 0f1f840004040002         nopl	33555460(%rax,%rax)
019c 8b8c24b0000000           movl	176(%rsp), %ecx
01a3 ba01000000               movl	$1, %edx
01a8 d3e2                     shll	%cl, %edx
01aa 488bf0                   movq	%rax, %rsi
01ad 48b8ffffffffffffffff     movabsq	$-1, %rax
01b7 e8c484eeff               callq	-1145660
01bc 0f1f84002c040003         nopl	50332716(%rax,%rax)
01c4 85c0                     testl	%eax, %eax
01c6 ba00000000               movl	$0, %edx
01cb 7405                     je	5
01cd ba01000000               movl	$1, %edx
01d2 85c0                     testl	%eax, %eax
01d4 488bbc24a8000000         movq	168(%rsp), %rdi
01dc 0f850d000000             jne	13
01e2 488b9c24a8000000         movq	168(%rsp), %rbx
01ea e91d000000               jmp	29
01ef 8b772c                   movl	44(%rdi), %esi
01f2 48c1e603                 shlq	$3, %rsi
01f6 488bdf                   movq	%rdi, %rbx
01f9 488bfe                   movq	%rsi, %rdi
01fc e90b000000               jmp	11
0201 488bdf                   movq	%rdi, %rbx
0204 488bfb                   movq	%rbx, %rdi
0207 ba00000000               movl	$0, %edx
020c 488b842498000000         movq	152(%rsp), %rax
0214 4885c0                   testq	%rax, %rax
0217 0f852c010000             jne	300
021d 4c8b8424a0000000         movq	160(%rsp), %r8
0225 4d85c0                   testq	%r8, %r8
0228 899424b4000000           movl	%edx, 180(%rsp)
022f 0f848c000000             je	140
0235 48baa8620028697f0000     movabsq	$140089619407528, %rdx
023f 4c8bdf                   movq	%rdi, %r11
0242 498b87b8010000           movq	440(%r15), %rax
0249 488d7830                 leaq	48(%rax), %rdi
024d 493bbfc8010000           cmpq	456(%r15), %rdi
0254 0f876d050000             ja	1389
025a 4989bfb8010000           movq	%rdi, 440(%r15)
0261 48c70001000000           movq	$1, (%rax)
0268 488bca                   movq	%rdx, %rcx
026b 49ba00000027697f0000     movabsq	$140089602605056, %r10
0275 492bca                   subq	%r10, %rcx
0278 894808                   movl	%ecx, 8(%rax)
027b 4833c9                   xorq	%rcx, %rcx
027e 89480c                   movl	%ecx, 12(%rax)
0281 4833c9                   xorq	%rcx, %rcx
0284 48894810                 movq	%rcx, 16(%rax)
0288 48894818                 movq	%rcx, 24(%rax)
028c 48894820                 movq	%rcx, 32(%rax)
0290 48894828                 movq	%rcx, 40(%rax)
0294 498bd3                   movq	%r11, %rdx
0297 498bc8                   movq	%r8, %rcx
029a 488bf0                   movq	%rax, %rsi
029d 48898424b8000000         movq	%rax, 184(%rsp)
02a5 6690                     nop
02a7 e8d480eeff               callq	-1146668
02ac 0f1f84001c050004         nopl	67110172(%rax,%rax)
02b4 488b8424b8000000         movq	184(%rsp), %rax
02bc e956020000               jmp	598
02c1 4c8bdf                   movq	%rdi, %r11
02c4 48baa8620028697f0000     movabsq	$140089619407528, %rdx
02ce 498b87b8010000           movq	440(%r15), %rax
02d5 488d7830                 leaq	48(%rax), %rdi
02d9 493bbfc8010000           cmpq	456(%r15), %rdi
02e0 0f87ee040000             ja	1262
02e6 4989bfb8010000           movq	%rdi, 440(%r15)
02ed 48c70001000000           movq	$1, (%rax)
02f4 488bca                   movq	%rdx, %rcx
02f7 49ba00000027697f0000     movabsq	$140089602605056, %r10
0301 492bca                   subq	%r10, %rcx
0304 894808                   movl	%ecx, 8(%rax)
0307 4833c9                   xorq	%rcx, %rcx
030a 89480c                   movl	%ecx, 12(%rax)
030d 4833c9                   xorq	%rcx, %rcx
0310 48894810                 movq	%rcx, 16(%rax)
0314 48894818                 movq	%rcx, 24(%rax)
0318 48894820                 movq	%rcx, 32(%rax)
031c 48894828                 movq	%rcx, 40(%rax)
0320 498bd3                   movq	%r11, %rdx
0323 488bf0                   movq	%rax, %rsi
0326 48898424c0000000         movq	%rax, 192(%rsp)
032e 90                       nop
032f e84c80eeff               callq	-1146804
0334 0f1f8400a4050005         nopl	83887524(%rax,%rax)
033c 488b8424c0000000         movq	192(%rsp), %rax
0344 e9ce010000               jmp	462
0349 899424b4000000           movl	%edx, 180(%rsp)
0350 4c8bdf                   movq	%rdi, %r11
0353 488b9424a0000000         movq	160(%rsp), %rdx
035b 4885d2                   testq	%rdx, %rdx
035e 0f850b000000             jne	11
0364 488bf8                   movq	%rax, %rdi
0367 498bd3                   movq	%r11, %rdx
036a e971010000               jmp	369
036f 4885d2                   testq	%rdx, %rdx
0372 0f8443000000             je	67
0378 48b978670028697f0000     movabsq	$140089619408760, %rcx
0382 8b5a08                   movl	8(%rdx), %ebx
0385 49ba00000027697f0000     movabsq	$140089602605056, %r10
038f 4903da                   addq	%r10, %rbx
0392 483b4b20                 cmpq	32(%rbx), %rcx
0396 0f8424000000             je	36
039c 483bd9                   cmpq	%rcx, %rbx
039f 0f841b000000             je	27
03a5 53                       pushq	%rbx
03a6 51                       pushq	%rcx
03a7 e8d4f1f9ff               callq	-396844
03ac 5b                       popq	%rbx
03ad 5b                       popq	%rbx
03ae 85db                     testl	%ebx, %ebx
03b0 0f8405000000             je	5
03b6 e905000000               jmp	5
03bb 4833f6                   xorq	%rsi, %rsi
03be eb07                     jmp	7
03c0 48c7c601000000           movq	$1, %rsi
03c7 85f6                     testl	%esi, %esi
03c9 4c899c24c8000000         movq	%r11, 200(%rsp)
03d1 4889842498000000         movq	%rax, 152(%rsp)
03d9 0f84a2000000             je	162
03df 4885d2                   testq	%rdx, %rdx
03e2 0f8444000000             je	68
03e8 49b878670028697f0000     movabsq	$140089619408760, %r8
03f2 8b4a08                   movl	8(%rdx), %ecx
03f5 49ba00000027697f0000     movabsq	$140089602605056, %r10
03ff 4903ca                   addq	%r10, %rcx
0402 4c3b4120                 cmpq	32(%rcx), %r8
0406 0f8420000000             je	32
040c 493bc8                   cmpq	%r8, %rcx
040f 0f8417000000             je	23
0415 51                       pushq	%rcx
0416 4150                     pushq	%r8
0418 e863f1f9ff               callq	-396957
041d 59                       popq	%rcx
041e 59                       popq	%rcx
041f 85c9                     testl	%ecx, %ecx
0421 0f84ba030000             je	954
0427 e900000000               jmp	0
042c 488bf2                   movq	%rdx, %rsi
042f 4885f6                   testq	%rsi, %rsi
0432 0f8428000000             je	40
0438 49b9806b0028697f0000     movabsq	$140089619409792, %r9
0442 8b4e08                   movl	8(%rsi), %ecx
0445 49ba00000027697f0000     movabsq	$140089602605056, %r10
044f 4903ca                   addq	%r10, %rcx
0452 4c3bc9                   cmpq	%rcx, %r9
0455 0f858f030000             jne	911
045b e900000000               jmp	0
0460 488bc6                   movq	%rsi, %rax
0463 8b760c                   movl	12(%rsi), %esi
0466 48c1e603                 shlq	$3, %rsi
046a 483b06                   cmpq	(%rsi), %rax
046d 6690                     nop
046f e80c7feeff               callq	-1147124
0474 0f1f8400e4060006         nopl	100665060(%rax,%rax)
047c e923000000               jmp	35
0481 488bb424a0000000         movq	160(%rsp), %rsi
0489 0f1f4000                 nopl	(%rax)
048d 48b8ffffffffffffffff     movabsq	$-1, %rax
0497 e8e481eeff               callq	-1146396
049c 0f1f84000c070007         nopl	117442316(%rax,%rax)
04a4 488bbc2498000000         movq	152(%rsp), %rdi
04ac 410fbe5740               movsbl	64(%r15), %edx
04b1 85d2                     testl	%edx, %edx
04b3 0f8540030000             jne	832
04b9 4c8bd0                   movq	%rax, %r10
04bc 49c1ea03                 shrq	$3, %r10
04c0 44895728                 movl	%r10d, 40(%rdi)
04c4 488bd7                   movq	%rdi, %rdx
04c7 4833d0                   xorq	%rax, %rdx
04ca 48c1ea15                 shrq	$21, %rdx
04ce 4883fa00                 cmpq	$0, %rdx
04d2 0f8545030000             jne	837
04d8 488b9424c8000000         movq	200(%rsp), %rdx
04e0 410fbe7740               movsbl	64(%r15), %esi
04e5 85f6                     testl	%esi, %esi
04e7 0f8548030000             jne	840
04ed 4c8bd2                   movq	%rdx, %r10
04f0 49c1ea03                 shrq	$3, %r10
04f4 4489572c                 movl	%r10d, 44(%rdi)
04f8 488bf7                   movq	%rdi, %rsi
04fb 4833f2                   xorq	%rdx, %rsi
04fe 48c1ee15                 shrq	$21, %rsi
0502 4883fe00                 cmpq	$0, %rsi
0506 0f854d030000             jne	845
050c 8b5224                   movl	36(%rdx), %edx
050f ffc2                     incl	%edx
0511 895724                   movl	%edx, 36(%rdi)
0514 488bc7                   movq	%rdi, %rax
0517 488bb42490000000         movq	144(%rsp), %rsi
051f 4885f6                   testq	%rsi, %rsi
0522 0f8429000000             je	41
0528 48b900600028697f0000     movabsq	$140089619406848, %rcx
0532 8b5e08                   movl	8(%rsi), %ebx
0535 49ba00000027697f0000     movabsq	$140089602605056, %r10
053f 4903da                   addq	%r10, %rbx
0542 483b4b48                 cmpq	72(%rbx), %rcx
0546 0f8505000000             jne	5
054c e905000000               jmp	5
0551 4833d2                   xorq	%rdx, %rdx
0554 eb07                     jmp	7
0556 48c7c201000000           movq	$1, %rdx
055d 85d2                     testl	%edx, %edx
055f 0f852f000000             jne	47
0565 48898424d0000000         movq	%rax, 208(%rsp)
056d 48bf488aa11507000000     movabsq	$30427679304, %rdi
0577 488bd6                   movq	%rsi, %rdx
057a 488bf7                   movq	%rdi, %rsi
057d 6690                     nop
057f e8fc7deeff               callq	-1147396
0584 0f1f8400f4070008         nopl	134219764(%rax,%rax)
058c 488b8424d0000000         movq	208(%rsp), %rax
0594 4885c0                   testq	%rax, %rax
0597 0f8446000000             je	70
059d 4885c0                   testq	%rax, %rax
05a0 0f8429000000             je	41
05a6 48bba8620028697f0000     movabsq	$140089619407528, %rbx
05b0 8b7808                   movl	8(%rax), %edi
05b3 49ba00000027697f0000     movabsq	$140089602605056, %r10
05bd 4903fa                   addq	%r10, %rdi
05c0 483b5f40                 cmpq	64(%rdi), %rbx
05c4 0f8505000000             jne	5
05ca e905000000               jmp	5
05cf 4833d2                   xorq	%rdx, %rdx
05d2 eb07                     jmp	7
05d4 48c7c201000000           movq	$1, %rdx
05db 85d2                     testl	%edx, %edx
05dd 0f8432010000             je	306
05e3 488bb42490000000         movq	144(%rsp), %rsi
05eb 48c7c224000000           movq	$36, %rdx
05f2 488d1416                 leaq	(%rsi,%rdx), %rdx
05f6 410fbe7f40               movsbl	64(%r15), %edi
05fb 85ff                     testl	%edi, %edi
05fd 0f8573020000             jne	627
0603 488bd8                   movq	%rax, %rbx
0606 488b8424a8000000         movq	168(%rsp), %rax
060e 48c1e803                 shrq	$3, %rax
0612 4c8bd3                   movq	%rbx, %r10
0615 49c1ea03                 shrq	$3, %r10
0619 f0                       lock
061a 440fb112                 cmpxchgl	%r10d, (%rdx)
061e bf01000000               movl	$1, %edi
0623 7405                     je	5
0625 bf00000000               movl	$0, %edi
062a 488bc2                   movq	%rdx, %rax
062d 4833c3                   xorq	%rbx, %rax
0630 48c1e815                 shrq	$21, %rax
0634 4883f800                 cmpq	$0, %rax
0638 0f8556020000             jne	598
063e 83e701                   andl	$1, %edi
0641 4d8b9758040000           movq	1112(%r15), %r10
0648 418502                   testl	%eax, (%r10)
064b 85ff                     testl	%edi, %edi
064d 0f8508000000             jne	8
0653 488bfb                   movq	%rbx, %rdi
0656 e905faffff               jmp	-1531
065b 8b9424b4000000           movl	180(%rsp), %edx
0662 85d2                     testl	%edx, %edx
0664 0f847f000000             je	127
066a 4885f6                   testq	%rsi, %rsi
066d 0f8429000000             je	41
0673 48b800600028697f0000     movabsq	$140089619406848, %rax
067d 8b5e08                   movl	8(%rsi), %ebx
0680 49ba00000027697f0000     movabsq	$140089602605056, %r10
068a 4903da                   addq	%r10, %rbx
068d 483b4348                 cmpq	72(%rbx), %rax
0691 0f8505000000             jne	5
0697 e905000000               jmp	5
069c 4833d2                   xorq	%rdx, %rdx
069f eb07                     jmp	7
06a1 48c7c201000000           movq	$1, %rdx
06a8 85d2                     testl	%edx, %edx
06aa 0f852c000000             jne	44
06b0 48bf8094a11507000000     movabsq	$30427681920, %rdi
06ba 488bd6                   movq	%rsi, %rdx
06bd 488bf7                   movq	%rdi, %rsi
06c0 0f1f8000000000           nopl	(%rax)
06c7 e8b47ceeff               callq	-1147724
06cc 0f1f84003c09000a         nopl	167774524(%rax,%rax)
06d4 488bb42490000000         movq	144(%rsp), %rsi
06dc 488d561c                 leaq	28(%rsi), %rdx
06e0 be01000000               movl	$1, %esi
06e5 f0                       lock
06e6 0fc132                   xaddl	%esi, (%rdx)
06e9 4881c4f0000000           addq	$240, %rsp
06f0 5d                       popq	%rbp
06f1 493ba750040000           cmpq	1104(%r15), %rsp
06f8 0f87ae010000             ja	430
06fe c3                       retq
06ff 4881c4f0000000           addq	$240, %rsp
0706 5d                       popq	%rbp
0707 493ba750040000           cmpq	1104(%r15), %rsp
070e 0f87ae010000             ja	430
0714 c3                       retq
0715 48898424d0000000         movq	%rax, 208(%rsp)
071d 48ba489d0627697f0000     movabsq	$140089603038536, %rdx
0727 498b87b8010000           movq	440(%r15), %rax
072e 488d7828                 leaq	40(%rax), %rdi
0732 493bbfc8010000           cmpq	456(%r15), %rdi
0739 0f8799010000             ja	409
073f 4989bfb8010000           movq	%rdi, 440(%r15)
0746 48c70001000000           movq	$1, (%rax)
074d 488bca                   movq	%rdx, %rcx
0750 49ba00000027697f0000     movabsq	$140089602605056, %r10
075a 492bca                   subq	%r10, %rcx
075d 894808                   movl	%ecx, 8(%rax)
0760 4833c9                   xorq	%rcx, %rcx
0763 89480c                   movl	%ecx, 12(%rax)
0766 4833c9                   xorq	%rcx, %rcx
0769 48894810                 movq	%rcx, 16(%rax)
076d 48894818                 movq	%rcx, 24(%rax)
0771 48894820                 movq	%rcx, 32(%rax)
0775 488bf0                   movq	%rax, %rsi
0778 48898424d8000000         movq	%rax, 216(%rsp)
0780 0f1f8000000000           nopl	(%rax)
0787 e8f47beeff               callq	-1147916
078c 0f1f8400fc09000b         nopl	184551932(%rax,%rax)
0794 488b8424d8000000         movq	216(%rsp), %rax
079c e96b010000               jmp	363
07a1 4883ff00                 cmpq	$0, %rdi
07a5 0f8460f9ffff             je	-1696
07ab 48893c24                 movq	%rdi, (%rsp)
07af e8cc18faff               callq	-386868
07b4 e952f9ffff               jmp	-1710
07b9 48893c24                 movq	%rdi, (%rsp)
07bd e8bee7f9ff               callq	-399426
07c2 e8b97df9ff               callq	-426567
07c7 488bd2                   movq	%rdx, %rdx
07ca e8b18ff9ff               callq	-421967
07cf e9c0faffff               jmp	-1344
07d4 488bd2                   movq	%rdx, %rdx
07d7 e8a48ff9ff               callq	-421980
07dc e93ffbffff               jmp	-1217
07e1 48891424                 movq	%rdx, (%rsp)
07e5 e896e7f9ff               callq	-399466
07ea e891eaf9ff               callq	-398703
07ef e88c7df9ff               callq	-426612
07f4 e8877df9ff               callq	-426617
07f9 8b5728                   movl	40(%rdi), %edx
07fc 48c1e203                 shlq	$3, %rdx
0800 4883fa00                 cmpq	$0, %rdx
0804 0f84affcffff             je	-849
080a 48891424                 movq	%rdx, (%rsp)
080e e86d18faff               callq	-386963
0813 e9a1fcffff               jmp	-863
0818 e8637df9ff               callq	-426653
081d 4883f800                 cmpq	$0, %rax
0821 0f84b1fcffff             je	-847
0827 48893c24                 movq	%rdi, (%rsp)
082b e8501bfaff               callq	-386224
0830 e9a3fcffff               jmp	-861
0835 8b772c                   movl	44(%rdi), %esi
0838 48c1e603                 shlq	$3, %rsi
083c 4883fe00                 cmpq	$0, %rsi
0840 0f84a7fcffff             je	-857
0846 48893424                 movq	%rsi, (%rsp)
084a e83118faff               callq	-387023
084f e999fcffff               jmp	-871
0854 e8277df9ff               callq	-426713
0859 4883fa00                 cmpq	$0, %rdx
085d 0f84a9fcffff             je	-855
0863 48893c24                 movq	%rdi, (%rsp)
0867 e8141bfaff               callq	-386284
086c e99bfcffff               jmp	-869
0871 e80a7df9ff               callq	-426742
0876 8b3a                     movl	(%rdx), %edi
0878 48c1e703                 shlq	$3, %rdi
087c 4883ff00                 cmpq	$0, %rdi
0880 0f847dfdffff             je	-643
0886 48893c24                 movq	%rdi, (%rsp)
088a e8f117faff               callq	-387087
088f e96ffdffff               jmp	-657
0894 4883fb00                 cmpq	$0, %rbx
0898 0f84a0fdffff             je	-608
089e 48891424                 movq	%rdx, (%rsp)
08a2 e8d91afaff               callq	-386343
08a7 e992fdffff               jmp	-622
08ac 49baf1665698697f0000     movabsq	$140091504092913, %r10
08b6 4d899768040000           movq	%r10, 1128(%r15)
08bd e93ee7eeff               jmp	-1120450
08c2 49ba07675698697f0000     movabsq	$140091504092935, %r10
08cc 4d899768040000           movq	%r10, 1128(%r15)
08d3 e928e7eeff               jmp	-1120472
08d8 488bd2                   movq	%rdx, %rdx
08db e8a08ef9ff               callq	-422240
08e0 e990feffff               jmp	-368
08e5 e8967cf9ff               callq	-426858
08ea e8917cf9ff               callq	-426863
08ef 498b8700050000           movq	1280(%r15), %rax
08f6 49c7870005000000000000   movq	$0, 1280(%r15)
0901 49c7870805000000000000   movq	$0, 1288(%r15)
090c 4881c4f0000000           addq	$240, %rsp
0913 5d                       popq	%rbp
0914 e9e768f9ff               jmp	-431897
0919 f4                       hlt
091a f4                       hlt
091b f4                       hlt
091c f4                       hlt
091d f4                       hlt
091e f4                       hlt
091f f4                       hlt
