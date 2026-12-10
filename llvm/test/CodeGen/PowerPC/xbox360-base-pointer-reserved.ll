; RUN: llc -mtriple=powerpc64-unknown-xbox360 -verify-machineinstrs < %s | FileCheck %s

; The Xbox 360 keeps r1 only 8-byte aligned, so a vector the register allocator
; spills to a 16-byte slot makes the frame need realigning through a base
; pointer, r30, after the reserved registers were frozen. r30 must not have
; been handed out for anything else, or the epilogue restores r1 from it.

declare void @g(ptr)
declare <4 x float> @v()

define void @spills(ptr %p, ptr %q, ptr %r, ptr %s, ptr %t, ptr %u) {
; CHECK-LABEL: spills:
; CHECK:         std 30, -24(1)
; CHECK-NEXT:    mr 30, 1
; CHECK:         stdux 1, 1, 0
; CHECK-NOT:     {{(mr|clrldi|addi|ld|lwz|li) 30,}}
; CHECK:         mr 1, 30
; CHECK-NEXT:    ld 0, -8(1)
; CHECK-NEXT:    mtlr 0
; CHECK-NEXT:    ld 30, -24(1)
; CHECK-NEXT:    blr
  %a = call <4 x float> @v()
  %b = call <4 x float> @v()
  call void @g(ptr %p)
  call void @g(ptr %q)
  %c = fadd <4 x float> %a, %b
  store <4 x float> %c, ptr %p, align 16
  call void @g(ptr %r)
  call void @g(ptr %s)
  call void @g(ptr %t)
  call void @g(ptr %u)
  store <4 x float> %a, ptr %q, align 16
  call void @g(ptr %p)
  call void @g(ptr %q)
  call void @g(ptr %r)
  call void @g(ptr %s)
  call void @g(ptr %t)
  call void @g(ptr %u)
  ret void
}
