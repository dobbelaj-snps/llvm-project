; RUN: opt < %s -passes=convert-noalias,verify -S | FileCheck %s

; The new provenance phi for %iv.p must use the guard's provenance %iv.prov on the back edge.
define void @test_new_phi(ptr %p, i1 %c) {
entry:
  %p.decl = call ptr @llvm.noalias.decl.p0.p0.i64(ptr null, i64 0, metadata !0)
  %p.prov = call ptr @llvm.provenance.noalias.p0.p0.p0.p0.i64(ptr %p, ptr %p.decl, ptr null, ptr undef, i64 0, metadata !0)
  br label %for.body

for.body:
  %iv.prov = phi ptr [ %p.prov, %entry ], [ %iv.prov, %for.body ]
  %iv.p = phi ptr [ %p, %entry ], [ %p.inc.guard, %for.body ]
  store i32 0, ptr %iv.p
  %p.inc = getelementptr i32, ptr %iv.p, i32 1
  %p.inc.guard = call ptr @llvm.experimental.ptr.provenance.p0.p0(ptr %p.inc, ptr %iv.prov)
  br i1 %c, label %for.body, label %for.end

for.end:
  ret void
}

; CHECK-LABEL: @test_new_phi
; CHECK: %prov.iv.p = phi ptr [ %p, %entry ], [ %iv.prov, %for.body ]
; CHECK: store i32 0, ptr %iv.p, ptr_provenance ptr %prov.iv.p

; An existing provenance phi for %iv.p must use the guard's provenance %iv.prov.
define void @test_existing_phi(ptr %p, i1 %c) {
entry:
  %p.decl = call ptr @llvm.noalias.decl.p0.p0.i64(ptr null, i64 0, metadata !3)
  %p.prov = call ptr @llvm.provenance.noalias.p0.p0.p0.p0.i64(ptr %p, ptr %p.decl, ptr null, ptr undef, i64 0, metadata !3)
  br label %for.body

for.body:
  %iv.prov = phi ptr [ %p.prov, %entry ], [ %iv.prov, %for.body ]
  %iv.p = phi ptr [ %p, %entry ], [ %p.inc.guard, %for.body ]
  %prov.iv.p = phi ptr [ %p.prov, %entry ], [ %p.inc.guard, %for.body ]
  store i32 0, ptr %iv.p, ptr_provenance ptr %prov.iv.p
  %p.inc = getelementptr i32, ptr %iv.p, i32 1
  %p.inc.guard = call ptr @llvm.experimental.ptr.provenance.p0.p0(ptr %p.inc, ptr %iv.prov)
  br i1 %c, label %for.body, label %for.end

for.end:
  ret void
}

; CHECK-LABEL: @test_existing_phi
; CHECK: %prov.iv.p = phi ptr [ %p.prov, %entry ], [ %iv.prov, %for.body ]
; CHECK: store i32 0, ptr %iv.p, ptr_provenance ptr %prov.iv.p

declare ptr @llvm.noalias.decl.p0.p0.i64(ptr, i64, metadata)
declare ptr @llvm.provenance.noalias.p0.p0.p0.p0.i64(ptr, ptr, ptr, ptr, i64, metadata)
declare ptr @llvm.experimental.ptr.provenance.p0.p0(ptr, ptr)

!0 = !{!1}
!1 = distinct !{!1, !2, !"test_new_phi: p"}
!2 = distinct !{!2, !"test_new_phi"}
!3 = !{!4}
!4 = distinct !{!4, !5, !"test_existing_phi: p"}
!5 = distinct !{!5, !"test_existing_phi"}
