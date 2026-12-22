# GDB helper: print tracer register layout. Source from GDB.
define zregs
  printf "pc=%p sp=%p\n", $pc, $sp
  if $x8 != 0
    printf "aarch64 nr(x8)=%ld x0=%p x1=%p x2=%p\n", $x8, $x0, $x1, $x2
  else
    printf "x86_64 orig_rax=%ld rdi=%p rsi=%p rdx=%p\n", $orig_rax, $rdi, $rsi, $rdx
  end
end
document zregs
Print pc, sp and syscall argument registers.
end
