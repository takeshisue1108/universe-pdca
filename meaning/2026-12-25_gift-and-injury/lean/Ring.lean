/-! A ring of gifts cannot be a ranking of persons (Lean 4.9.0, core only).
`gives a b`: a gives b something that b does not return.  `below b a`: b stands below a. -/

inductive Chain {α : Type} (gives : α → α → Prop) : α → α → Prop
  | one  {a b : α}   : gives a b → Chain gives a b
  | more {a b c : α} : gives a b → Chain gives b c → Chain gives a c

/-- If every receiver stands below his giver and "below" is transitive, the last receiver of a chain of any length stands below the first giver. -/
theorem last_below_first {α : Type} {gives below : α → α → Prop}
    (receiver_below : ∀ a b, gives a b → below b a)
    (trans : ∀ a b c, below a b → below b c → below a c) :
    ∀ {a b : α}, Chain gives a b → below b a := by
  intro a b h
  induction h with
  | one g => exact receiver_below _ _ g
  | more g _ ih => exact trans _ _ _ ih (receiver_below _ _ g)

/-- So the gifts can never come back round, whatever the number of persons, if nobody stands below himself. -/
theorem no_ring {α : Type} {gives below : α → α → Prop}
    (receiver_below : ∀ a b, gives a b → below b a)
    (trans : ∀ a b c, below a b → below b c → below a c)
    (irrefl : ∀ a, ¬ below a a) :
    ∀ a : α, ¬ Chain gives a a :=
  fun a h => irrefl a (last_below_first receiver_below trans h)

/-- Two persons: asymmetry alone is enough. -/
theorem no_mutual {α : Type} {gives below : α → α → Prop}
    (receiver_below : ∀ a b, gives a b → below b a)
    (asymm : ∀ a b, below a b → ¬ below b a) :
    ∀ a b : α, ¬ (gives a b ∧ gives b a) :=
  fun a b h => asymm b a (receiver_below a b h.1) (receiver_below b a h.2)

/-- Transitivity is needed: three persons can give in a ring if "below" is only asymmetric. -/
def nextIs (a b : Fin 3) : Bool := b.val == (a.val + 1) % 3
theorem ring_of_three_possible :
    (∀ a b, nextIs b a = true → ¬ nextIs a b = true) ∧
    nextIs 0 1 = true ∧ nextIs 1 2 = true ∧ nextIs 2 0 = true := by decide
