import RamseyBlueprint.GeneralEncoding

namespace RamseyBlueprint

/-- Red neighbours precede blue neighbours, without interchanging colours. -/
def symZeroOrderCNF (n : Nat) : CNF :=
  (List.range (n - 2)).map fun j =>
    [⟨edgeVar n 0 (j+2), false⟩, ⟨edgeVar n 0 (j+1), true⟩]

structure VertexPerm (n : Nat) where
  toFun : Fin n → Fin n
  inj : ∀ i j, toFun i = toFun j → i = j
  surj : ∀ j, ∃ i, toFun i = j

def relabel {n : Nat} (c : EdgeColoring n) (p : Fin n → Fin n) : EdgeColoring n where
  color u v := c.color (p u) (p v)
  symm u v := c.symm (p u) (p v)

private theorem range_ne (k : Nat) : (List.finRange k).Pairwise (fun i j => i ≠ j) := by
  apply List.pairwise_iff_getElem.mpr
  intro i j hi hj hij heq
  have hv := congrArg Fin.val heq
  simp only [List.getElem_finRange] at hv
  change i = j at hv
  omega

private theorem get_inj {n : Nat} {xs : List (Fin n)}
    (hne : xs.Pairwise (fun i j => i ≠ j)) (i j : Fin xs.length)
    (h : xs[i.val] = xs[j.val]) : i = j := by
  apply Fin.ext
  apply Classical.byContradiction
  intro hval
  by_cases hlt : i.val < j.val
  · exact (List.pairwise_iff_getElem.mp hne i.val j.val i.isLt j.isLt hlt) h
  · have hgt : j.val < i.val := by omega
    exact (List.pairwise_iff_getElem.mp hne j.val i.val j.isLt i.isLt hgt) h.symm

private theorem inc_inj {k n : Nat} {f : Fin k → Fin n} (h : IsStrictlyInc f)
    (i j : Fin k) (heq : f i = f j) : i = j := by
  apply Fin.ext
  have hv := congrArg Fin.val heq
  apply Classical.byContradiction
  intro hne
  by_cases hij : i.val < j.val
  · have := h i j hij; omega
  · have hji : j.val < i.val := by omega
    have := h j i hji; omega

/-- Sorting an unordered injective clique recovers the approved increasing witness. -/
theorem hasMonoClique_of_injective {n k : Nat} (c : EdgeColoring n) (b : Bool)
    (f : Fin k → Fin n) (hinj : ∀ i j, f i = f j → i = j)
    (hcolor : ∀ i j, i ≠ j → c.color (f i) (f j) = b) : HasMonoClique c b k := by
  let xs := (List.finRange k).map f
  let le : Fin n → Fin n → Bool := fun u v => decide (u.val ≤ v.val)
  let ys := xs.mergeSort le
  have hlen : ys.length = k := by simp [ys, xs]
  have hxne : xs.Pairwise (fun u v => u ≠ v) := by
    apply List.pairwise_map.mpr
    exact (range_ne k).imp (fun hij heq => hij (hinj _ _ heq))
  have hyne : ys.Pairwise (fun u v => u ≠ v) :=
    (List.Perm.pairwise_iff (fun h => Ne.symm h) (List.mergeSort_perm xs le)).mpr hxne
  have hyle : ys.Pairwise (fun u v => le u v = true) := by
    apply List.sorted_mergeSort
    · intro a b d hab hbd
      exact decide_eq_true (Nat.le_trans (of_decide_eq_true hab) (of_decide_eq_true hbd))
    · intro a b
      by_cases hab : a.val ≤ b.val
      · simp [le, hab]
      · have hba : b.val ≤ a.val := by omega
        simp [le, hba]
  let g : Fin k → Fin n := fun i => ys[i.val]'(by rw [hlen]; exact i.isLt)
  have hg : IsStrictlyInc g := by
    intro i j hij
    have hl := List.pairwise_iff_getElem.mp hyle i.val j.val (by rw [hlen]; exact i.isLt)
      (by rw [hlen]; exact j.isLt) hij
    have hn := List.pairwise_iff_getElem.mp hyne i.val j.val (by rw [hlen]; exact i.isLt)
      (by rw [hlen]; exact j.isLt) hij
    have hle : (g i).val ≤ (g j).val := of_decide_eq_true hl
    have hne : (g i).val ≠ (g j).val := fun h => hn (Fin.ext h)
    omega
  refine ⟨g, hg, ?_⟩
  intro i j hij
  have hi : g i ∈ xs := List.mem_mergeSort.mp (List.getElem_mem _)
  have hj : g j ∈ xs := List.mem_mergeSort.mp (List.getElem_mem _)
  obtain ⟨u, _, hu⟩ := List.mem_map.mp hi
  obtain ⟨v, _, hv⟩ := List.mem_map.mp hj
  have huv : u ≠ v := by
    intro heq
    have hsame : g i = g j := by rw [← hu, ← hv, heq]
    have := hg i j hij
    rw [hsame] at this
    exact Nat.lt_irrefl _ this
  rw [← hu, ← hv]
  exact hcolor u v huv

/-- A clique in a renamed graph pulls back to a clique of the original colour. -/
theorem hasMonoClique_relabel {n k : Nat} (c : EdgeColoring n) (b : Bool)
    (p : Fin n → Fin n) (hp : ∀ i j, p i = p j → i = j)
    (h : HasMonoClique (relabel c p) b k) : HasMonoClique c b k := by
  obtain ⟨f, hinc, hc⟩ := h
  apply hasMonoClique_of_injective c b (fun i => p (f i))
  · intro i j heq
    exact inc_inj hinc i j (hp _ _ heq)
  · intro i j hne
    by_cases hij : i.val < j.val
    · exact hc i j hij
    · have hji : j.val < i.val := by
        have : i.val ≠ j.val := fun h => hne (Fin.ext h)
        omega
      rw [c.symm]
      exact hc j i hji

/-- Full colour-preserving clique invariance under every vertex permutation. -/
theorem hasMonoClique_relabel_iff {n k : Nat} (c : EdgeColoring n) (b : Bool)
    (p : VertexPerm n) : HasMonoClique (relabel c p.toFun) b k ↔ HasMonoClique c b k := by
  constructor
  · exact hasMonoClique_relabel c b p.toFun p.inj
  · intro h
    classical
    let inv : Fin n → Fin n := fun j => Classical.choose (p.surj j)
    have hi : ∀ j, p.toFun (inv j) = j := fun j => Classical.choose_spec (p.surj j)
    obtain ⟨f, hinc, hc⟩ := h
    apply hasMonoClique_of_injective (relabel c p.toFun) b (fun i => inv (f i))
    · intro i j heq
      apply inc_inj hinc i j
      have he := congrArg p.toFun heq
      simpa only [hi] using he
    · intro i j hne
      change c.color (p.toFun (inv (f i))) (p.toFun (inv (f j))) = b
      rw [hi, hi]
      by_cases hij : i.val < j.val
      · exact hc i j hij
      · have hji : j.val < i.val := by
          have : i.val ≠ j.val := fun h => hne (Fin.ext h)
          omega
        rw [c.symm]
        exact hc j i hji

/-- In particular the asymmetric red-s/blue-t alternative is permutation invariant. -/
theorem ramsey_alternative_relabel_iff {n : Nat} (s t : Nat) (c : EdgeColoring n)
    (p : VertexPerm n) :
    (HasMonoClique (relabel c p.toFun) true s ∨ HasMonoClique (relabel c p.toFun) false t) ↔
    (HasMonoClique c true s ∨ HasMonoClique c false t) := by
  rw [hasMonoClique_relabel_iff, hasMonoClique_relabel_iff]

private def colourRank (b : Bool) : Nat := if b then 0 else 1

/-- Sort only vertices 1..n-1; vertex 0 remains fixed. -/
theorem exists_zero_order_perm {m : Nat} (c : EdgeColoring (m+1)) :
    ∃ p : VertexPerm (m+1), p.toFun 0 = 0 ∧
      ∀ i j : Fin m, i.val < j.val →
        c.color (p.toFun 0) (p.toFun j.succ) = true →
        c.color (p.toFun 0) (p.toFun i.succ) = true := by
  let key : Fin m → Nat := fun i => colourRank (c.color 0 i.succ)
  let le : Fin m → Fin m → Bool := fun i j => decide (key i ≤ key j)
  let xs := (List.finRange m).mergeSort le
  have hlen : xs.length = m := by simp [xs]
  have hne : xs.Pairwise (fun i j => i ≠ j) :=
    (List.Perm.pairwise_iff (fun h => Ne.symm h) (List.mergeSort_perm (List.finRange m) le)).mpr (range_ne m)
  let q : Fin m → Fin m := fun i => xs[i.val]'(by rw [hlen]; exact i.isLt)
  have qinj : ∀ i j, q i = q j → i = j := by
    intro i j heq
    have he := get_inj hne ⟨i.val, by rw [hlen]; exact i.isLt⟩
      ⟨j.val, by rw [hlen]; exact j.isLt⟩ heq
    exact Fin.ext (congrArg (fun x : Fin xs.length => x.val) he)
  have qsurj : ∀ j, ∃ i, q i = j := by
    intro j
    have hm : j ∈ xs := List.mem_mergeSort.mpr (mem_finRange_all j)
    obtain ⟨i, hi, he⟩ := List.mem_iff_getElem.mp hm
    exact ⟨⟨i, by rw [← hlen]; exact hi⟩, he⟩
  let p : VertexPerm (m+1) := {
    toFun := Fin.cases 0 (fun i => (q i).succ)
    inj := by
      intro u
      refine Fin.cases ?_ (fun i => ?_) u
      · intro v
        refine Fin.cases ?_ (fun j => ?_) v
        · intro _; rfl
        · intro h
          exact False.elim (Fin.succ_ne_zero (q j) h.symm)
      · intro v
        refine Fin.cases ?_ (fun j => ?_) v
        · intro h
          exact False.elim (Fin.succ_ne_zero (q i) h)
        · intro h
          exact congrArg Fin.succ (qinj i j (Fin.succ_inj.mp h))
    surj := by
      intro v
      refine Fin.cases ?_ (fun j => ?_) v
      · exact ⟨0, rfl⟩
      · obtain ⟨i, hi⟩ := qsurj j
        exact ⟨i.succ, congrArg Fin.succ hi⟩ }
  refine ⟨p, rfl, ?_⟩
  have hs : xs.Pairwise (fun i j => le i j = true) := by
    apply List.sorted_mergeSort
    · intro a b d hab hbd
      exact decide_eq_true (Nat.le_trans (of_decide_eq_true hab) (of_decide_eq_true hbd))
    · intro a b
      by_cases hab : key a ≤ key b
      · simp [le, hab]
      · have hba : key b ≤ key a := by omega
        simp [le, hba]
  intro i j hij hj
  have hl := List.pairwise_iff_getElem.mp hs i.val j.val (by rw [hlen]; exact i.isLt)
    (by rw [hlen]; exact j.isLt) hij
  have hle : colourRank (c.color 0 (q i).succ) ≤ colourRank (c.color 0 (q j).succ) :=
    of_decide_eq_true hl
  change c.color 0 (q j).succ = true at hj
  change c.color 0 (q i).succ = true
  cases hi : c.color 0 (q i).succ <;> simp_all [colourRank]

private theorem ordered_cnf_sat {m : Nat} (c : EdgeColoring (m+1))
    (horder : ∀ i j : Fin m, i.val < j.val → c.color 0 j.succ = true → c.color 0 i.succ = true) :
    evalCNF (coloringToAssign c) (symZeroOrderCNF (m+1)) = true := by
  apply (evalCNF_true_iff _ _).mpr
  intro cl hcl
  obtain ⟨j, hj, rfl⟩ := List.mem_map.mp hcl
  have hjlt := List.mem_range.mp hj
  have hi : j < m := by omega
  have hnext : j+1 < m := by omega
  have h := horder ⟨j, hi⟩ ⟨j+1, hnext⟩ (by simp)
  have ha := coloringToAssign_edgeVar c (0 : Fin (m+1)) (⟨j, hi⟩ : Fin m).succ
  have hb := coloringToAssign_edgeVar c (0 : Fin (m+1)) (⟨j+1, hnext⟩ : Fin m).succ
  change coloringToAssign c (edgeVar (m+1) 0 (j+1)) = _ at ha
  change coloringToAssign c (edgeVar (m+1) 0 (j+2)) = _ at hb
  simp only [evalClause, evalLit, Bool.or_false]
  rw [ha, hb]
  cases h1 : c.color 0 (⟨j, hi⟩ : Fin m).succ <;>
    cases h2 : c.color 0 (⟨j+1, hnext⟩ : Fin m).succ <;> simp_all

private theorem general_sat_of_no_cliques {s t n : Nat} (c : EdgeColoring n)
    (hr : ¬ HasMonoClique c true s) (hb : ¬ HasMonoClique c false t) :
    evalCNF (coloringToAssign c) (generalRamseyCNF s t n) = true := by
  apply (evalCNF_true_iff _ _).mpr
  intro cl hm
  rcases List.mem_append.mp hm with h | h
  · obtain ⟨f, hf, rfl⟩ := List.mem_map.mp h
    exact generalCliqueClause_true_of_no_clique c true f (increasingWitnesses_sound hf) hr
  · obtain ⟨f, hf, rfl⟩ := List.mem_map.mp h
    exact generalCliqueClause_true_of_no_clique c false f (increasingWitnesses_sound hf) hb

/-- Sound zero-neighbour order symmetry breaking, for every asymmetric s,t and every n. -/
theorem sym_zero_order_unsat_implies_ramsey (s t n : Nat)
    (hu : Unsatisfiable (symZeroOrderCNF n ++ generalRamseyCNF s t n)) :
    RamseyUpperBound s t n := by
  intro c
  apply Classical.byContradiction
  intro hno
  cases n with
  | zero =>
    have hs := general_sat_of_no_cliques c (fun h => hno (Or.inl h)) (fun h => hno (Or.inr h))
    have hf := hu (coloringToAssign c)
    change evalCNF (coloringToAssign c) (generalRamseyCNF s t 0) = false at hf
    rw [hs] at hf
    exact Bool.noConfusion hf
  | succ m =>
    obtain ⟨p, _, hp⟩ := exists_zero_order_perm c
    let d := relabel c p.toFun
    have hs := general_sat_of_no_cliques d
      (fun h => hno (Or.inl (hasMonoClique_relabel c true p.toFun p.inj h)))
      (fun h => hno (Or.inr (hasMonoClique_relabel c false p.toFun p.inj h)))
    have ho : evalCNF (coloringToAssign d) (symZeroOrderCNF (m+1)) = true :=
      ordered_cnf_sat d hp
    have hf := hu (coloringToAssign d)
    rw [evalCNF_append, ho, hs] at hf
    exact Bool.noConfusion hf

end RamseyBlueprint
