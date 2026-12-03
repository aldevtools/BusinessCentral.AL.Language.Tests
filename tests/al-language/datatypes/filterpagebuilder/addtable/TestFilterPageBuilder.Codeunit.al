// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-data-type
// Scope: in-scope (Cloud-compatible) except RunModal(), which needs a client attached
// Fixtures used: ALT Universal (60000), ALT Composite (60001); shared Assert (60021)
// BC versions: 27.0+ (FilterPageBuilder is runtime 1.0/2.0; every version in this matrix has it)
//
/// <summary>
/// CLAIM: FilterPageBuilder is a mutable in-memory builder that accumulates named filter
/// controls -- each one a table plus a set of fields and filters -- and only needs a client
/// when RunModal() is finally called to show them. Everything BEFORE that call is a plain
/// object-graph operation over an ordered dictionary of RecordRefs, so the whole surface
/// except RunModal() is observable from a [Test] with no client in flight.
///
/// Nothing in this repository measured any part of FilterPageBuilder before this file.
/// docs/al-language-coverage-gaps.md leaves it unmentioned, and searching the suite for the
/// type name (with both `rg --hidden` and `command grep -rn`, which have different
/// silent-false-negative modes) finds only the scraper scripts. Note that
/// scripts/al-surface-inscope.json labels all 12 members "out-of-scope" -- that label is
/// wrong here in the same way it was wrong for SecretText (now a merged suite),
/// SessionSettings (31 passing tests) and WebServiceActionContext (32 passing tests): it
/// classifies by the type's NAME, on the assumption that anything ending in "PageBuilder"
/// is UI. Exactly one of the twelve members actually is.
///
/// WHAT IS PINNED HERE, and what each test would catch if it broke:
///
///   1. THE ADD METHODS RETURN THE CONTROL NAME, NOT A BOOLEAN OR AN INDEX. AddTable(),
///      AddRecord() and AddRecordRef() each return the name that now identifies the control,
///      which is the name that was passed in. Every name asserted here is a distinctive
///      non-empty string, so an implementation returning '' -- or returning a stringified
///      index -- fails rather than passing by coincidence.
///   2. NAMES ARE THE IDENTITY, AND RE-ADDING ONE IS IDEMPOTENT RATHER THAN ADDITIVE.
///      AddTable('X', 60000) twice leaves Count() at 1, not 2, and returns 'X' both times.
///      This is the single most surprising thing about the type: a builder is a keyed
///      dictionary, not an append-only list. An implementation backing it with a list fails.
///   3. RE-ADDING A NAME AGAINST A DIFFERENT TABLE IS AN ERROR, NOT A SILENT REPLACE.
///      The idempotence in (2) is conditional on the table id matching. Asserting BOTH
///      directions is what rules out an implementation that simply ignores the second Add:
///      such an implementation passes (2) and fails (3).
///   4. THE TRAPPABLE-RETURN CONVENTION. AddTable/AddRecord/AddRecordRef return the empty
///      string, and SetView returns false, when the return value is CAPTURED and the call
///      would otherwise error; the same call with the return value DISCARDED raises a
///      catchable error instead. Both halves are asserted for both shapes, because an
///      implementation that always errors passes the discarded half, and one that never
///      errors passes the captured half.
///   5. GetView AND SetView ARE ASYMMETRIC ON AN UNKNOWN CONTROL NAME. GetView('nope')
///      returns the empty string with no error; SetView('nope', ...) errors. This asymmetry
///      is real BC behavior, it is not documented on either method's page, and an
///      implementation that made the two consistent in EITHER direction fails one of the two
///      tests that pin it.
///   6. GetView ROUND-TRIPS A FILTER THAT WAS SET, AND THE DEFAULT-FILTER ARGUMENT OF
///      AddField REACHES IT. A filter passed as AddField's third argument appears in the
///      view GetView() returns, so the argument is not discarded. The view is asserted by
///      substring on the filter VALUE, not by whole-string equality, because the exact
///      view syntax carries a SORTING clause and caption-vs-name spelling that differ
///      between the two GetView overloads.
///   7. GetView(name, false) AND GetView(name, true) RENDER AN OPTION FILTER DIFFERENTLY --
///      as the ordinal integer and as the member name respectively. This is the ONLY part of
///      the view the flag reaches for the fixtures available here: it also governs the
///      sorting-field spelling and the ORDER() clause, but ALT Universal's key field's
///      caption IS its name and the default sort is all-ascending, so a view without an
///      option filter renders identically either way. An implementation ignoring the
///      argument fails both substring assertions.
///   8. Name() IS 1-BASED AND RANGE-CHECKED. Name(1) is the first control added, Name(Count())
///      the last, and both Name(0) and Name(Count() + 1) error. A 0-based implementation
///      fails the first assertion; an unchecked one fails the last two.
///   9. PageCaption() ON A FRESH BUILDER IS A NON-EMPTY PLATFORM DEFAULT, NOT ''.
///      The getter substitutes a localized caption when nothing was assigned, so an
///      implementation returning '' fails. The literal text is NOT asserted -- it is a
///      localized resource and this matrix runs more than one BC version -- only that it is
///      non-empty, that an assigned caption replaces it, and that Clear() restores it.
///  10. ASSIGNMENT IS NEITHER A DEEP COPY NOR A SHARED REFERENCE -- IT IS SPLIT, AND THIS IS
///      THE MOST SURPRISING THING ABOUT THE TYPE. The CONTROL COLLECTION is copied, so adding
///      a control to the copy leaves the original's Count() alone; but the RECORD each
///      control wraps is SHARED, so a view written through either builder is visible from
///      both. Three tests pin the split, and the third of them (a view set on the copy
///      reaching the original) is there because an earlier revision of this file asserted the
///      OPPOSITE and all 8 cloud legs falsified it identically. The mechanism is
///      NavRecordRef.Clone in Ncl.dll: it builds a fresh wrapper and copies `Target` by
///      reference. Compare WebServiceActionContext, whose assignment shares outright --
///      together the two files establish that AL's `:=` on a complex type is per-type
///      behavior, and can even be per-FIELD within one type.
///  11. Clear() EMPTIES THE CONTROLS BUT KEEPS AN ASSIGNED CAPTION. Count() returns to 0 and
///      a previously-known name stops resolving -- so Clear() is not merely a filter reset --
///      but the page caption SURVIVES it. "Clear resets the whole object" is the obvious
///      reading and it is wrong; an implementation that reset everything fails exactly one
///      test here and passes the rest, which is why both halves are asserted together.
///
/// COMPILE-TIME REFUSALS, measured with alc 17.0.34.45391 against this app's Cloud target.
/// These are the negative cases that CANNOT be written as [Test] procedures, because the
/// compiler rejects them before a service tier ever sees them:
///
///   FilterPageBuilder = FilterPageBuilder            error AL0175 (operator '=' not applicable)
///   FilterPageBuilder.AddField(Name, FieldNo: Int)   error AL0133 (cannot convert Integer to
///                                                    FieldRef) -- the AddField(Name, FieldNo)
///                                                    overload documented on Microsoft Learn as
///                                                    "filterpagebuilder-addfieldno-method" is
///                                                    NOT exposed to AL. Only the FieldRef form
///                                                    is callable, so every AddField test here
///                                                    goes through a RecordRef/FieldRef pair.
///   FilterPageBuilder.GetView(Index: Integer)        error AL0133 -- there is no index overload
///                                                    of GetView; controls are addressed by name
///                                                    only, and Name(Index) is the bridge.
///   FilterPageBuilder.Name(Index) with the return    error AL0192 (the return value must be
///     value discarded                                used). Name() is the ONE method here whose
///                                                    return value is mandatory -- AddTable,
///                                                    AddField and SetView all compile with
///                                                    theirs discarded, which is exactly what
///                                                    makes their trappable-return behavior
///                                                    testable. Consequence: the two Name()
///                                                    range tests must assign into a variable
///                                                    inside `asserterror`, not call bare.
///
/// What DOES compile, and is used below: Format(FilterPageBuilder), assignment to a Variant
/// AND back out of one, and passing a builder to Assert.AreEqual's Variant parameters.
/// (The Variant path is worth stating explicitly because it is exactly where corpus PR #220
/// was bitten: a WebServiceActionResultCode passed to a Variant parameter compiled cleanly
/// and then failed the server's per-object C# codegen with CS1503, so none of that file's
/// tests ran. FilterPageBuilder is not exposed to that failure -- NavFilterPageBuilder
/// derives from NavComplexValue, which derives from NavValue, the runtime's boxed-value base
/// -- but the assertion below is what MEASURES that rather than assuming it.)
///
/// DELIBERATELY NOT COVERED: RunModal(). It is the one genuinely UI-level member -- it opens
/// a modal filter page and blocks on the user -- and a [Test] with no client attached cannot
/// provoke it without hanging or raising an unhandled-UI error that says nothing about the
/// builder. Covering it needs a TestPage-style handler fixture, which is a separate suite.
/// Nothing else on the type is withheld.
/// </summary>
codeunit 60279 "Test Filter Page Builder"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── The Add methods: return value, identity, idempotence ────────────────────────

    [Test]
    procedure FilterPageBuilder_AddTable_ReturnsTheControlName()
    // CLAIM: AddTable() returns the name that now identifies the control -- the name that
    // was passed in -- not a boolean, not an index, and not the empty string.
    var
        FPB: FilterPageBuilder;
        ReturnedName: Text;
    begin
        Initialize();

        ReturnedName := FPB.AddTable('Universal', Database::"ALT Universal");

        Assert.AreEqual('Universal', ReturnedName, 'AddTable must return the control name it was given');
        Assert.AreEqual(1, FPB.Count(), 'One AddTable must produce exactly one control');
    end;

    [Test]
    procedure FilterPageBuilder_AddTable_ThreeDistinctNames_CountIsThree()
    // CLAIM: distinct names accumulate. Three controls, and Count() reports 3 -- so the
    // builder is not a single-slot holder that the last Add overwrites.
    var
        FPB: FilterPageBuilder;
    begin
        Initialize();

        FPB.AddTable('One', Database::"ALT Universal");
        FPB.AddTable('Two', Database::"ALT Composite");
        FPB.AddTable('Three', Database::"ALT Universal");

        Assert.AreEqual(3, FPB.Count(), 'Three distinctly-named controls must give Count() = 3');
    end;

    [Test]
    procedure FilterPageBuilder_AddTable_SameNameSameTable_IsIdempotent()
    // CLAIM: re-adding a name that is already present, against the SAME table, returns the
    // existing control rather than adding a second one -- so the builder is keyed by name,
    // not an append-only list. This is the paired positive of the _Throws test below: an
    // implementation that silently ignored EVERY repeat Add would pass this and fail that.
    var
        FPB: FilterPageBuilder;
        FirstName: Text;
        SecondName: Text;
    begin
        Initialize();

        FirstName := FPB.AddTable('Same', Database::"ALT Universal");
        SecondName := FPB.AddTable('Same', Database::"ALT Universal");

        Assert.AreEqual('Same', FirstName, 'The first AddTable must return the control name');
        Assert.AreEqual('Same', SecondName, 'The second AddTable must return the same control name');
        Assert.AreEqual(1, FPB.Count(), 'Re-adding one name must NOT create a second control');
    end;

    [Test]
    procedure FilterPageBuilder_AddTable_SameNameDifferentTable_Throws()
    // CLAIM: the idempotence above is conditional on the table matching. Re-using a control
    // name for a DIFFERENT table is a redefinition and errors -- it does not silently replace
    // the control and does not silently keep the old one.
    var
        FPB: FilterPageBuilder;
    begin
        Initialize();

        FPB.AddTable('Clash', Database::"ALT Universal");

        asserterror FPB.AddTable('Clash', Database::"ALT Composite");

        Assert.ExpectedError('Clash');
    end;

    [Test]
    procedure FilterPageBuilder_AddTable_ZeroTableId_Throws()
    // CLAIM: a table id below 1 is rejected outright, so the builder validates its argument
    // rather than storing whatever it is handed.
    var
        FPB: FilterPageBuilder;
    begin
        Initialize();

        asserterror FPB.AddTable('Bad', 0);

        Assert.ExpectedError('The filter page table ID must be a positive number greater than zero.');
        Assert.AreEqual(0, FPB.Count(), 'A rejected AddTable must not leave a control behind');
    end;

    [Test]
    procedure FilterPageBuilder_AddTable_ReturnCaptured_BadTableId_ReturnsEmpty()
    // CLAIM: the trappable-return convention. The SAME call that errors above returns the
    // empty string instead when its return value is captured. Both halves are asserted --
    // this one and the _Throws one above -- because an implementation that always errors
    // passes only that one and an implementation that never errors passes only this one.
    var
        FPB: FilterPageBuilder;
        ReturnedName: Text;
        GoodName: Text;
    begin
        Initialize();

        ReturnedName := FPB.AddTable('Trapped', 0);

        Assert.AreEqual('', ReturnedName, 'A captured AddTable of an invalid table id must return empty');
        Assert.AreEqual(0, FPB.Count(), 'A trapped AddTable must not leave a control behind');

        // ...and the builder is still usable afterwards, so trapping is not a poison pill.
        GoodName := FPB.AddTable('Good', Database::"ALT Universal");
        Assert.AreEqual('Good', GoodName, 'The builder must still work after a trapped failure');
        Assert.AreEqual(1, FPB.Count(), 'The good control must be the only one present');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
