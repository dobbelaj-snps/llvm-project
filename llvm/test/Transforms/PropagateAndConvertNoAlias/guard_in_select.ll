; RUN: opt < %s -passes=convert-noalias,verify -S | FileCheck %s

; An existing provenance select for %s must use the guard's provenance %q.prov.
define void @test_existing_select(ptr %p, ptr %q, i1 %c) {
entry:
  %p.decl = call ptr @llvm.noalias.decl.p0.p0.i64(ptr null, i64 0, metadata !0)
  %p.prov = call ptr @llvm.provenance.noalias.p0.p0.p0.p0.i64(ptr %p, ptr %p.decl, ptr null, ptr undef, i64 0, metadata !0)
  %q.decl = call ptr @llvm.noalias.decl.p0.p0.i64(ptr null, i64 0, metadata !6)
  %q.prov = call ptr @llvm.provenance.noalias.p0.p0.p0.p0.i64(ptr %q, ptr %q.decl, ptr null, ptr undef, i64 0, metadata !6)
  %q.guard = call ptr @llvm.experimental.ptr.provenance.p0.p0(ptr %q, ptr %q.prov)
  %s = select i1 %c, ptr %p, ptr %q.guard
  %prov.s = select i1 %c, ptr %p.prov, ptr %q.guard
  store i32 0, ptr %s, ptr_provenance ptr %prov.s
  ret void
}

; CHECK-LABEL: @test_existing_select
; CHECK: %prov.s = select i1 %c, ptr %p.prov, ptr %q.prov
; CHECK: store i32 0, ptr %s, ptr_provenance ptr %prov.s

; A provenance select used by %r.guard through an addrspacecast must use %q.guard's provenance %q.prov.
define void @test_select_addrspacecast(ptr %p, ptr %q, ptr addrspace(1) %r, i1 %c) {
entry:
  %p.decl = call ptr @llvm.noalias.decl.p0.p0.i64(ptr null, i64 0, metadata !3)
  %p.prov = call ptr @llvm.provenance.noalias.p0.p0.p0.p0.i64(ptr %p, ptr %p.decl, ptr null, ptr undef, i64 0, metadata !3)
  %q.decl = call ptr @llvm.noalias.decl.p0.p0.i64(ptr null, i64 0, metadata !8)
  %q.prov = call ptr @llvm.provenance.noalias.p0.p0.p0.p0.i64(ptr %q, ptr %q.decl, ptr null, ptr undef, i64 0, metadata !8)
  %q.guard = call ptr @llvm.experimental.ptr.provenance.p0.p0(ptr %q, ptr %q.prov)
  %prov.s = select i1 %c, ptr %p.prov, ptr %q.guard
  %prov.s.as = addrspacecast ptr %prov.s to ptr addrspace(1)
  %r.guard = call ptr addrspace(1) @llvm.experimental.ptr.provenance.p1.p1(ptr addrspace(1) %r, ptr addrspace(1) %prov.s.as)
  store i32 0, ptr addrspace(1) %r.guard
  ret void
}

; CHECK-LABEL: @test_select_addrspacecast
; CHECK: %prov.s = select i1 %c, ptr %p.prov, ptr %q.prov
; CHECK: %prov.s.as = addrspacecast ptr %prov.s to ptr addrspace(1)
; CHECK: store i32 0, ptr addrspace(1) %r, ptr_provenance ptr addrspace(1) %prov.s.as

declare ptr @llvm.noalias.decl.p0.p0.i64(ptr, i64, metadata)
declare ptr @llvm.provenance.noalias.p0.p0.p0.p0.i64(ptr, ptr, ptr, ptr, i64, metadata)
declare ptr @llvm.experimental.ptr.provenance.p0.p0(ptr, ptr)
declare ptr addrspace(1) @llvm.experimental.ptr.provenance.p1.p1(ptr addrspace(1), ptr addrspace(1))

!0 = !{!1}
!1 = distinct !{!1, !2, !"test_existing_select: p"}
!2 = distinct !{!2, !"test_existing_select"}
!3 = !{!4}
!4 = distinct !{!4, !5, !"test_select_addrspacecast: p"}
!5 = distinct !{!5, !"test_select_addrspacecast"}
!6 = !{!7}
!7 = distinct !{!7, !2, !"test_existing_select: q"}
!8 = !{!9}
!9 = distinct !{!9, !5, !"test_select_addrspacecast: q"}
