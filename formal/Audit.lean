import Lean
import Proofs

open Lean

-- Reject additional foundational assumptions, including sorryAx and native proofs.
run_cmd do
  let env ← getEnv
  let mut total := 0
  for mod in env.header.moduleNames do
    unless (`Proofs).isPrefixOf mod do continue
    let some idx := env.getModuleIdx? mod | throwError "missing module {mod}"
    for name in env.header.moduleData[idx.toNat]!.constNames do
      let some decl := env.find? name | throwError "missing declaration {name}"
      if decl.isAxiom then throwError "local axiom {name}"
      if decl.isTheorem then
        total := total + 1
        for ax in ← collectAxioms name do
          unless #[`propext, `Classical.choice, `Quot.sound].contains ax do
            throwError "unapproved axiom {ax} in {name}"
  for name in #[`Generator.lowerBound, `Generator.Model.distinct,
                `Generator.Model.exhaustive, `Generator.Model.rotate,
                `Generator.Model.exchange, `Generator.Model.prism,
                `Generator.Prism.attainable, `Generator.Prism.connected,
                `Generator.onlyRetrace, `Generator.count,
                `Generator.Seeing.twoStep, `Generator.Seeing.mediated,
                `Generator.Seeing.openCount, `Generator.Seeing.allEdges,
                `Generator.Seeing.sameCounts, `Generator.Balance.cut,
                `Generator.Balance.fixedTotal, `Generator.Balance.relative,
                `Generator.Balance.distinguishes, `Generator.Balance.alternating,
                `Generator.Balance.inverse, `Generator.Balance.unit,
                `Generator.Witness.twoApart,
                `Generator.Witness.noStationary,
                `Generator.Witness.recover,
                `Generator.Witness.echo,
                `Generator.Witness.update,
                `Generator.Witness.invariant,
                `Generator.Witness.uniqueDelay,
                `Generator.Witness.generate,
                `Generator.Timeline.forcedController,
                `Generator.Timeline.extraPhase,
                `Generator.Timeline.polar,
                `Generator.Timeline.agrees,
                `Generator.Timeline.equivalence,
                `Generator.Timeline.lock,
                `Generator.Timeline.existence,
                `Generator.Timeline.uniqueWitness,
                `Generator.Timeline.uniqueTarget,
                `Generator.Timeline.dual,
                `Generator.Timeline.samePast,
                `Generator.Articulation.everyChoice,
                `Generator.Articulation.boundary,
                `Generator.Articulation.readBit,
                `Generator.Articulation.faithful,
                `Generator.Core.mixed,
                `Generator.Core.forkIff,
                `Generator.Core.composite,
                `Generator.Core.sixWithoutFork,
                `Generator.Core.twoFlips,
                `Generator.Core.alternating,
                `Generator.Core.threeUnequal,
                `Generator.LocalCount.separate,
                `Generator.LocalCount.fromTwo,
                `Generator.LocalCount.continuation,
                `Generator.LocalCount.allLengths,
                `Generator.LocalCount.exactly,
                `Generator.LocalCount.oneIff,
                `Generator.LocalCount.oneOrigin,
                `Generator.LocalCount.threeCycle,
                `Generator.Persistence.minimumTwo,
                `Generator.Persistence.pair,
                `Generator.Persistence.minimumFour,
                `Generator.Persistence.Square.balanced,
                `Generator.Persistence.Square.edges,
                `Generator.Persistence.Square.symmetric,
                `Generator.Persistence.Square.sustained,
                `Generator.Persistence.Square.sameCounts,
                `Generator.Separation.distinct,
                `Generator.Separation.minimum,
                `Generator.Separation.counts,
                `Generator.Separation.cyclePairs,
                `Generator.Separation.decodeIff,
                `Generator.Separation.propagate,
                `Generator.Separation.prism,
                `Generator.Separation.minimumFromOne,
                `Generator.Separation.Examples.attained,
                `Generator.Separation.Examples.dropSingle,
                `Generator.Separation.Examples.dropDouble,
                `Generator.Separation.Examples.dropOpening,
                `Generator.Separation.Examples.larger,
                `Generator.Visibility.factor,
                `Generator.Visibility.blindTest,
                `Generator.Visibility.noMerge,
                `Generator.Visibility.invisibleIff,
                `Generator.Visibility.compareClass,
                `Generator.Visibility.Controls.parallelControl,
                `Generator.Visibility.Controls.singleFails,
                `Generator.Visibility.Controls.doubleFails,
                `Generator.Reference.obstruction,
                `Generator.Reference.construct,
                `Generator.Reference.returns,
                `Generator.Reference.stable,
                `Generator.Reference.sustained,
                `Generator.Reference.visibilityIff,
                `Generator.Reference.minimum,
                `Generator.Reference.spacing,
                `Generator.Reference.forcePrism,
                `Generator.Reference.repeatable,
                `Generator.Reference.fromAnchor,
                `Generator.Reference.anchorIff,
                `Generator.Reference.derive,
                `Generator.Reference.realized,
                `Generator.Reference.parallelFails,
                `Generator.Reference.pauseFails,
                `Generator.Reference.drainRetention,
                `Generator.Reference.recheckFails] do
    unless (env.find? name).any (·.isTheorem) do
      throwError "missing theorem {name}"
  logInfo m!"Checked dependencies of {total} theorem declarations (including generated lemmas)."
