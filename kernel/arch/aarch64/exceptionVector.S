.section .text.vectors
.global _interruptStart
.extern endlos
.extern IRQ_same_el_with_SP_ELx

// Initialisierung
_interruptStart:
    // Lädt Adresse des vektors (label später definiert), speichert sie in vbar_el2 -> msr für spezielles system register, ldr für allgemeines register
    ldr x0,=vectors
    msr vbar_el2,x0

    // Maskierung für Interrupts
    msr daif,xzr

    // IMO = 4. Register in HCR_EL2, 1 = lässt Interrupts in EL2 durch
    mrs x0, HCR_EL2
    orr x0, x0, #(1 << 4)  // orr = bitwise or
    msr HCR_EL2, x0

    // isb = Änderungen direkt wirksam machen
    isb
    ret



// Makro = Code der später injiziert werden kann, Name vector, Param label => Springt zur Adresse label nach Verschieben
// .p2align sorgt für richtige Off-Sets -> 2^7 = 128 Grenzen
.macro vector label
.p2align 7
b \label
.endm

// vector table must be 2048-byte aligned
.p2align 11
vectors:
    // EL2 SP0 stack
    vector endlos //Syn
    vector endlos //IRQ
    vector endlos //FIQ
    vector endlos //SError

    // EL2 own stack (kernel mode)
    vector endlos
    vector IRQ_same_el_with_SP_ELx
    vector endlos
    vector endlos

    // 64-bit EL0-1->EL2 (user mode)
    vector endlos
    vector endlos
    vector endlos
    vector endlos

    // 32-bit EL0-1->EL2 (user mode)
    vector endlos
    vector endlos
    vector endlos
    vector endlos