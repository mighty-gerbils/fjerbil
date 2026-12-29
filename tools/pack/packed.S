	.section .rodata
	.global packed, packed_size
	.balign 16
packed:	.incbin "fj.zst"
packed_end:
	.balign 8
packed_size:	.quad packed_end - packed
	.section .note.GNU-stack,""
