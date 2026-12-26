	.section .rodata
	.global packed, packed_end
	.balign 16
packed:	.incbin "fj.zst"
packed_end:
	.section .note.GNU-stack,"",@progbits
