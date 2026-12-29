// Split from TestTestPart.al (corpus restructure): the tests of this file that belong to objects/page/properties/general.

codeunit 50143 "Test TestPart Obj"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Row: Record "ALT TestPart Row";
    begin
        Row.DeleteAll();
    end;

    local procedure SeedRow(Grp: Code[10]; LineNo: Integer; Descr: Text[50])
    var
        Row: Record "ALT TestPart Row";
    begin
        Row.Init();
        Row.Grp := Grp;
        Row."Line No." := LineNo;
        Row.Descr := Descr;
        Row.Insert();
    end;

    // Three rows in key order. Row 2 shares its Descr with row 3, which is what the
    // FindFirstField/FindNextField pair needs; row 1's Descr is unique, which is what the
    // not-found arm needs.
    local procedure SeedThreeRows()
    begin
        SeedRow('A', 10, 'Alpha');
        SeedRow('A', 20, 'Shared');
        SeedRow('A', 30, 'Shared');
    end;

    // ── Visible / Enabled / Editable: the three members TestPart overrides ──────────

    [Test]
    procedure TestPart_Visible_AnswersTrueForAReachablePart()
    // CLAIM, and it is a NARROWER claim than the one this test was first written to make:
    // Visible() answers true for a part that is reachable at all.
    //
    // The first revision asserted the pair -- a Visible = true part answering true and a
    // Visible = false part answering false on the same open host -- and all 8 cloud legs
    // falsified it identically, with "The part with ID = 1318487454 was not found on the
    // page." That is the finding, and it is a sharper fact than the assertion it replaced:
    // a part declared Visible = false is NOT RENDERED INTO THE TEST PAGE'S CONTROL TREE AT
    // ALL, so `Host.Hidden` does not resolve and there is no handle on which to call
    // Visible(). Visible() can therefore never be observed returning false from AL.
    //
    // The corollary is what the negative arm below pins instead: reaching an invisible part
    // is a catchable error naming it, not a handle that reports false.
    var
        Host: TestPage "ALT TestPart Host";
    begin
        Initialize();
        SeedThreeRows();

        Host.OpenEdit();

        Assert.IsTrue(Host.Lines.Visible(),
            'a part that is reachable at all must report visible');
        Host.Close();
    end;

    [Test]
    procedure TestPart_Enabled_AnswersTrueForAReachablePart()
    // CLAIM: the same narrowing applies to Enabled(). The fixture's disabled part is also
    // declared Visible = false, so it is unreachable for the reason above and the pair
    // cannot be formed through it either.
    //
    // Ncl.dll is worth stating here because it makes the limitation precise rather than
    // vague: NavTestPart DOES override ALEnabled as `return testPart.Enabled;`, reading the
    // part control's own metadata. The override exists and is real; what the tier
    // establishes is that AL cannot reach a control whose Enabled would be false, because
    // the routes to one go through a part that is not in the tree.
    var
        Host: TestPage "ALT TestPart Host";
    begin
        Initialize();
        SeedThreeRows();

        Host.OpenEdit();

        Assert.IsTrue(Host.Lines.Enabled(),
            'a part that is reachable at all must report enabled');
        Host.Close();
    end;

    [Test]
    procedure TestPart_Editable_IsNotDrivenByTheHostControlsEditableProperty()
    // CLAIM, and this one INVERTS what the test first asserted: Editable = false on the
    // HOST'S PART CONTROL does NOT make the part report non-editable.
    //
    // The first revision asserted the opposite -- that the same part page hosted with
    // Editable = false would answer false -- and all 8 cloud legs falsified it identically.
    // So the property does not propagate to what TestPart.Editable() reports; the two
    // controls over the same part page agree, and the surprising direction is the true one.
    //
    // Both halves are asserted together, and the AreEqual is the load-bearing one: it states
    // the two controls agree DESPITE differing in the host property, which is exactly the
    // claim an implementation honoring the host property would fail.
    var
        Host: TestPage "ALT TestPart Host";
    begin
        Initialize();
        SeedThreeRows();

        Host.OpenEdit();

        Assert.IsTrue(Host.Lines.Editable(),
            'a part hosted without an Editable property must report editable');
        Assert.IsTrue(Host.ReadOnlyLines.Editable(),
            'Editable = false on the HOST''s part control does not make the part report non-editable');
        Assert.AreEqual(Host.Lines.Editable(), Host.ReadOnlyLines.Editable(),
            'two controls over the same part page must agree, despite differing in the host''s Editable property');
        Host.Close();
    end;

    // ── Caption: inherited, and reads the part page ─────────────────────────────────

    [Test]
    procedure TestPart_Caption_ReadsThePartPageNotTheHost()
    // CLAIM: Caption() returns the PART PAGE's caption, not the host page's. All three
    // captions in play are spelled differently, so neither assertion can pass by coincidence.
    var
        Host: TestPage "ALT TestPart Host";
    begin
        Initialize();
        SeedThreeRows();

        Host.OpenEdit();

        Assert.AreEqual('Part Lines Caption', Host.Lines.Caption(),
            'Caption() must return the part page''s own caption');
        Assert.AreNotEqual('Host Page Caption', Host.Lines.Caption(),
            'Caption() must not return the hosting page''s caption');
        Host.Close();
    end;

    [Test]
    procedure TestPart_Caption_ReadsThePartPageNotTheControlOverride()
    // CLAIM: when the hosting CONTROL overrides the caption, Caption() still answers the part
    // page's own caption. This is the half the default host cannot decide -- there the control
    // has no caption and both readings agree. Ncl.dll predicts it (ALCaption returns
    // TestPage.Caption); this test is the measurement.
    var
        CaptionHost: TestPage "ALT TestPart Caption Host";
    begin
        Initialize();
        SeedThreeRows();

        CaptionHost.OpenEdit();

        Assert.AreEqual('Part Lines Caption', CaptionHost.Lines.Caption(),
            'Caption() must answer the part page''s caption even when the control overrides it');
        Assert.AreNotEqual('Control Level Caption', CaptionHost.Lines.Caption(),
            'Caption() must not answer the hosting control''s caption override');
        CaptionHost.Close();
    end;
}
