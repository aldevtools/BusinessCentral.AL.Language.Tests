// The cells of PageTriggerVetoState.al, H1 to H4. One test codeunit: it owns the SingleInstance codeunit "PTA V4 State".
codeunit 86133 "PTA V4 Tests"
{
    Subtype = Test;

    var
        C: Codeunit "PTA V4 Run";

    // H1: a page call raises first, then the write. The test names give the page and its trigger; ...More holds further
    // cells of the same page.
    [Test]
    procedure RaiseFirst_CardUnnamedTrigger()
    begin
        C.Start('H1.CU0');
        C.Check('Y.I.-.A', 'v=1/b/ {I Ti M Tm A Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.-.C', 'v!E9 C!E9 {I Ti M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.-.X', 'v=2/a/ {I Ti M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.EA.A', 'E!Ex v=1// {I Ti M Tm A Cl}1,2a,3a, s=closed');
        C.Check('Y.I.EA.C', 'E!Ex v!E9 C!E9 {I Ti M Tm Cl}1,2a,3a, s=closed');
        C.Check('Y.I.EA.X', 'E!Ex v=2/a/ {I Ti M Tm Cl}1,2a,3a, s=closed');
        C.Check('Y.I.V.A', 'V!Ed v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.I.V.X', 'V!Ed X=No v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.I.VA.A', 'V!Ed v=1/b/ {I Ti}1,2a,3a, s=closed');
        C.Check('Y.I.VA.X', 'V!Ed X=No v=1/b/ {I Ti}1,2a,3a, s=closed');
        C.Check('Y.I.W.A', 'W!Ed v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.I.W.X', 'W!Ed X=No v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.M.-.A', 'v=1/b/ {M Tm A Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.-.C', 'v!E9 C!E9 {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.-.X', 'v=2/a/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.E.A', 'E!Ex v=1/b/ {M Tm A Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.E.C', 'E!Ex v!E9 C!E9 {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.E.X', 'E!Ex v=2/a/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.EA.A', 'E!Ex v=1/a/ {M Tm A Cl}1a,2a,3a, s=closed');
        C.Check('Y.M.EA.C', 'E!Ex v!E9 C!E9 {M Tm Cl}1a,2a,3a, s=closed');
        C.Check('Y.M.EA.X', 'E!Ex v=2/a/ {M Tm Cl}1a,2a,3a, s=closed');
        C.Check('Y.M.VA.X', 'V!Ed X=No v=1/b/ {}1a,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_CardUnnamedTrigger_More()
    begin
        C.Start('H1.CU0');
        C.Check('Y.I.B.A', 'V!Ed E!Ea v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.I.B.C', 'V!Ed E!Ea v!E9 C!E9 {I Ti}2a,3a, s=closed');
        C.Check('Y.I.B.X', 'V!Ed E!Ea X=No v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.I.V.C', 'V!Ed v!E9 C!E9 {I Ti}2a,3a, s=closed');
        C.Check('Y.I.VA.C', 'V!Ed v!E9 C!E9 {I Ti}1,2a,3a, s=closed');
        C.Check('Y.I.W.C', 'W!Ed v!E9 C!E9 {I Ti}2a,3a, s=closed');
        C.Check('Y.I.E.A', 'E!Ex v=2/b/ {I Ti M Tm A Cl}2b,3a, s=closed');
        C.Check('Y.M.W.C', 'W!Ed v!E9 C!E9 {}1a,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_CardUnnamedTriggerDelayedInsert()
    begin
        C.Start('H1.CU1');
        C.Check('Y.I.-.C', 'v!E9 C!E9 {I Ti Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.-.X', 'v=2/a/ {I Ti Cl}1b,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_CardUnnamedTriggerDelayedInsert_More()
    begin
        C.Start('H1.CU1');
        C.Check('Y.I.-.A', 'v=1/b/ {I Ti A Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.E.A', 'E!Ex v=2/b/ {I Ti M Tm A Cl}2b,3a, s=closed');
        C.Check('Y.I.E.C', 'E!Ex v!E9 C!E9 {I Ti M Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.E.X', 'E!Ex v=3/a/ {I Ti M Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.EA.A', 'E!Ex v=2/a/ {I Ti A Cl}2a,3a, s=closed');
        C.Check('Y.I.EA.C', 'E!Ex v!E9 C!E9 {I Ti Cl}2a,3a, s=closed');
        C.Check('Y.I.EA.X', 'E!Ex v=2/a/ {I Ti Cl}2a,3a, s=closed');
        C.Check('Y.I.B.A', 'V!Eb E!Ea v=1/b/ {I Ti Cl}1b,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_ListUnnamedTrigger()
    begin
        C.Start('H1.LU0');
        C.Check('Y.I.-.A', 'v=1/b/ {I Ti M Tm A Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.-.C', 'v!E9 C!E9 {I Ti M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.EA.A', 'E!Ex v=1// {I Ti M Tm A Cl}1,2a,3a, s=closed');
        C.Check('Y.I.EA.C', 'E!Ex v!E9 C!E9 {I Ti M Tm Cl}1,2a,3a, s=closed');
        C.Check('Y.I.V.A', 'V!Eb v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.I.VA.A', 'V!Eb v=1/b/ {I Ti}1,2a,3a, s=closed');
        C.Check('Y.I.W.A', 'W!Eb v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.M.-.A', 'v=1/b/ {M Tm A Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.-.C', 'v!E9 C!E9 {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.-.X', 'v=2/a/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.E.A', 'E!Ex v=1/b/ {M Tm A Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.E.C', 'E!Ex v!E9 C!E9 {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.E.X', 'E!Ex v=2/a/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.EA.A', 'E!Ex v=1/a/ {M Tm A Cl}1a,2a,3a, s=closed');
        C.Check('Y.M.EA.C', 'E!Ex v!E9 C!E9 {M Tm Cl}1a,2a,3a, s=closed');
        C.Check('Y.M.EA.X', 'E!Ex v=2/a/ {M Tm Cl}1a,2a,3a, s=closed');
        C.Check('Y.M.V.A', 'V!Eb v=1/b/ {}1a,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_ListUnnamedTrigger_More()
    begin
        C.Start('H1.LU0');
        C.Check('Y.I.-.X', 'v=0// {Cl Cl Cl Cl I Ti M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.B.A', 'V!Eb E!Ea v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.I.B.C', 'V!Eb E!Ea v!E9 C!E9 {I Ti}2a,3a, s=closed');
        C.Check('Y.I.E.A', 'E!Ex v=2/b/ {I Ti M Tm A Cl}2b,3a, s=closed');
        C.Check('Y.I.E.C', 'E!Ex v!E9 C!E9 {I Ti M Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.E.X', 'E!Ex v=3/a/ {I Ti M Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.EA.X', 'E!Ex v=0// {I Ti M Tm Cl}1,2a,3a, s=closed');
        C.Check('Y.I.V.C', 'V!Eb v!E9 C!E9 {I Ti}2a,3a, s=closed');
        C.Check('Y.I.VA.C', 'V!Eb v!E9 C!E9 {I Ti}1,2a,3a, s=closed');
        C.Check('Y.I.W.C', 'W!Eb v!E9 C!E9 {I Ti}2a,3a, s=closed');
        C.Check('Y.I.B.X', 'V!Eb E!Ea X=No v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.M.B.A', 'V!Eb E!Ea v=1/b/ {}1a,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_ListUnnamedTriggerDelayedInsert()
    begin
        C.Start('H1.LU1');
        C.Check('Y.I.-.C', 'v!E9 C!E9 {I Ti Cl}1b,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_ListUnnamedTriggerDelayedInsert_More()
    begin
        C.Start('H1.LU1');
        C.Check('Y.I.-.A', 'v=1/b/ {I Ti A Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.-.X', 'v=0// {I Ti Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.E.A', 'E!Ex v=2/b/ {I Ti M Tm A Cl}2b,3a, s=closed');
        C.Check('Y.I.E.C', 'E!Ex v!E9 C!E9 {I Ti M Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.E.X', 'E!Ex v=3/a/ {I Ti M Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.EA.A', 'E!Ex v=2/a/ {I Ti A Cl}2a,3a, s=closed');
        C.Check('Y.I.EA.C', 'E!Ex v!E9 C!E9 {I Ti Cl}2a,3a, s=closed');
        C.Check('Y.I.EA.X', 'E!Ex v=0// {I Ti Cl}2a,3a, s=closed');
        C.Check('Y.I.B.X', 'V!Eb E!Ea X=No v=1/b/ {I Ti}1b,2a,3a, s=closed');
        C.Check('Y.I.B.A', 'V!Eb E!Ea v=1/b/ {I Ti Cl}1b,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_CardNamedTrigger()
    begin
        C.Start('H1.CN0');
        C.Check('N.I.-.A', 'n!E1 A!E2 v=1/b/ C!E2 {I M Tm M Tm}2a,3a, s=closed');
        C.Check('N.I.-.C', 'n!E1 C!E2 v!E9 C!E9 {I M Tm}2a,3a, s=closed');
        C.Check('N.I.-.X', 'n!E1 X!E2 v=1/b/ C!E2 {I M Tm M Tm}2a,3a, s=closed');
        C.Check('N.I.EA.A', 'n!E1 E!E2 A!E2 v=1/b/ C!E2 {I M Tm M Tm M Tm}2a,3a, s=closed');
        C.Check('N.I.EA.C', 'n!E1 E!E2 C!E2 v!E9 C!E9 {I M Tm M Tm}2a,3a, s=closed');
        C.Check('N.I.EA.X', 'n!E1 E!E2 X!E2 v=1/b/ C!E2 {I M Tm M Tm M Tm}2a,3a, s=closed');
        C.Check('N.M.-.A', 'v=1/a/ {M A Cl}1a,2a,3a, s=closed');
        C.Check('N.M.-.C', 'v!E9 C!E9 {M Cl}1a,2a,3a, s=closed');
        C.Check('N.M.-.X', 'v=2/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.M.E.A N.M.EA.A', 'E!Ex v=1/a/ {M A Cl}1a,2a,3a, s=closed');
        C.Check('N.M.E.C N.M.EA.C', 'E!Ex v!E9 C!E9 {M Cl}1a,2a,3a, s=closed');
        C.Check('N.M.E.X N.M.EA.X', 'E!Ex v=2/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('Y.I.-.A', 'v=1/b/ {I Ti M Tm A Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.-.C', 'v!E9 C!E9 {I Ti M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.-.X', 'v=2/a/ {I Ti M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.EA.A', 'E!Ex v=1// {I Ti M Tm A Cl}1,2a,3a, s=closed');
        C.Check('Y.I.EA.C', 'E!Ex v!E9 C!E9 {I Ti M Tm Cl}1,2a,3a, s=closed');
        C.Check('Y.I.EA.X', 'E!Ex v=2/a/ {I Ti M Tm Cl}1,2a,3a, s=closed');
        C.Check('Y.I.V.A', 'V!Ed v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.I.V.X', 'V!Ed X=No v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.I.VA.A', 'V!Ed v=1/b/ {I Ti}1,2a,3a, s=closed');
        C.Check('Y.I.VA.X', 'V!Ed X=No v=1/b/ {I Ti}1,2a,3a, s=closed');
        C.Check('Y.I.W.A', 'W!Ed v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.I.W.X', 'W!Ed X=No v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.M.-.A', 'v=1/b/ {M Tm A Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.-.C', 'v!E9 C!E9 {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.-.X', 'v=2/a/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.E.A', 'E!Ex v=1/b/ {M Tm A Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.E.C', 'E!Ex v!E9 C!E9 {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.E.X', 'E!Ex v=2/a/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.EA.A', 'E!Ex v=1/a/ {M Tm A Cl}1a,2a,3a, s=closed');
        C.Check('Y.M.EA.C', 'E!Ex v!E9 C!E9 {M Tm Cl}1a,2a,3a, s=closed');
        C.Check('Y.M.EA.X', 'E!Ex v=2/a/ {M Tm Cl}1a,2a,3a, s=closed');
        C.Check('N.M.V.A', 'V!Ed v=1/b/ {}1a,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_CardNamedTrigger_More()
    begin
        C.Start('H1.CN0');
        C.Check('Y.I.B.A', 'V!Ed E!Ea v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.I.B.C', 'V!Ed E!Ea v!E9 C!E9 {I Ti}2a,3a, s=closed');
        C.Check('Y.I.B.X', 'V!Ed E!Ea X=No v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.I.V.C', 'V!Ed v!E9 C!E9 {I Ti}2a,3a, s=closed');
        C.Check('Y.I.VA.C', 'V!Ed v!E9 C!E9 {I Ti}1,2a,3a, s=closed');
        C.Check('Y.I.W.C', 'W!Ed v!E9 C!E9 {I Ti}2a,3a, s=closed');
        C.Check('N.I.B.A', 'V!Ed E!Ea v=1/b/ {I}2a,3a, s=closed');
        C.Check('N.M.B.A', 'V!Ed E!Ea v=1/b/ {}1a,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_CardNamedTriggerDelayedInsert()
    begin
        C.Start('H1.CN1');
        C.Check('N.I.-.C', 'v!E9 C!E9 {I Cl}2a,3a, s=closed');
        C.Check('Y.I.-.C', 'v!E9 C!E9 {I Ti Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.-.X', 'v=2/a/ {I Ti Cl}1b,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_CardNamedTriggerDelayedInsert_More()
    begin
        C.Start('H1.CN1');
        C.Check('Y.I.-.A', 'v=1/b/ {I Ti A Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.E.A', 'E!Ex v=2/b/ {I Ti M Tm A Cl}2b,3a, s=closed');
        C.Check('Y.I.E.C', 'E!Ex v!E9 C!E9 {I Ti M Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.E.X', 'E!Ex v=3/a/ {I Ti M Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.EA.A', 'E!Ex v=2/a/ {I Ti A Cl}2a,3a, s=closed');
        C.Check('Y.I.EA.C', 'E!Ex v!E9 C!E9 {I Ti Cl}2a,3a, s=closed');
        C.Check('Y.I.EA.X', 'E!Ex v=2/a/ {I Ti Cl}2a,3a, s=closed');
        C.Check('N.I.-.A', 'v!E9 C!E9 {I A Cl}2a,3a, s=closed');
        C.Check('Y.I.V.C', 'V!Eb v!E9 C!E9 {I Ti Cl}1b,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_CardExtensionTrigger()
    begin
        C.Start('H1.CX0');
        C.Check('X.I.-.A', 'n!E1 A!E2 v=1/b/ C!E2 {XI XM Tm XM Tm}2a,3a, s=closed');
        C.Check('X.I.-.C', 'n!E1 C!E2 v!E9 C!E9 {XI XM Tm}2a,3a, s=closed');
        C.Check('X.I.-.X', 'n!E1 X!E2 v=1/b/ C!E2 {XI XM Tm XM Tm}2a,3a, s=closed');
        C.Check('X.I.EA.A', 'n!E1 E!E2 A!E2 v=1/b/ C!E2 {XI XM Tm XM Tm XM Tm}2a,3a, s=closed');
        C.Check('X.I.EA.C', 'n!E1 E!E2 C!E2 v!E9 C!E9 {XI XM Tm XM Tm}2a,3a, s=closed');
        C.Check('X.I.EA.X', 'n!E1 E!E2 X!E2 v=1/b/ C!E2 {XI XM Tm XM Tm XM Tm}2a,3a, s=closed');
        C.Check('Y.I.-.A', 'v=1/b/ {XI Ti XM Tm A Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.-.C', 'v!E9 C!E9 {XI Ti XM Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.-.X', 'v=2/a/ {XI Ti XM Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.EA.A', 'E!Ex v=1// {XI Ti XM Tm A Cl}1,2a,3a, s=closed');
        C.Check('Y.I.EA.C', 'E!Ex v!E9 C!E9 {XI Ti XM Tm Cl}1,2a,3a, s=closed');
        C.Check('Y.I.EA.X', 'E!Ex v=2/a/ {XI Ti XM Tm Cl}1,2a,3a, s=closed');
        C.Check('Y.I.V.A', 'V!Ed v=1/b/ {XI Ti}2a,3a, s=closed');
        C.Check('Y.I.V.X', 'V!Ed X=No v=1/b/ {XI Ti}2a,3a, s=closed');
        C.Check('Y.I.VA.A', 'V!Ed v=1/b/ {XI Ti}1,2a,3a, s=closed');
        C.Check('Y.I.VA.X', 'V!Ed X=No v=1/b/ {XI Ti}1,2a,3a, s=closed');
        C.Check('Y.I.W.A', 'W!Ed v=1/b/ {XI Ti}2a,3a, s=closed');
        C.Check('Y.I.W.X', 'W!Ed X=No v=1/b/ {XI Ti}2a,3a, s=closed');
        C.Check('X.M.E.A', 'E!Ex v=1/a/ {XM A Cl}1a,2a,3a, s=closed');
        C.Check('Y.M.-.A', 'v=1/b/ {XM Tm A Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.E.X', 'E!Ex v=2/a/ {XM Tm Cl}1b,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_CardExtensionTrigger_More()
    begin
        C.Start('H1.CX0');
        C.Check('X.I.E.A', 'E!Ex v=2/b/ {XI XM Tm A Cl}2b,3a, s=closed');
        C.Check('X.I.E.C', 'E!Ex v!E9 C!E9 {XI XM Tm Cl}2b,3a, s=closed');
        C.Check('X.I.E.X', 'E!Ex v=3/a/ {XI XM Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.B.A', 'V!Ed E!Ea v=1/b/ {XI Ti}2a,3a, s=closed');
        C.Check('Y.I.B.C', 'V!Ed E!Ea v!E9 C!E9 {XI Ti}2a,3a, s=closed');
        C.Check('Y.I.B.X', 'V!Ed E!Ea X=No v=1/b/ {XI Ti}2a,3a, s=closed');
        C.Check('Y.I.E.A', 'E!Ex v=2/b/ {XI Ti XM Tm A Cl}2b,3a, s=closed');
        C.Check('Y.I.E.C', 'E!Ex v!E9 C!E9 {XI Ti XM Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.E.X', 'E!Ex v=3/a/ {XI Ti XM Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.V.C', 'V!Ed v!E9 C!E9 {XI Ti}2a,3a, s=closed');
        C.Check('Y.I.VA.C', 'V!Ed v!E9 C!E9 {XI Ti}1,2a,3a, s=closed');
        C.Check('Y.I.W.C', 'W!Ed v!E9 C!E9 {XI Ti}2a,3a, s=closed');
        C.Check('X.I.VA.C', 'n!E1 V!Ed v!E9 C!E9 {XI}2a,3a, s=closed');
        C.Check('X.M.B.A', 'V!Ed E!Ea v=1/b/ {}1a,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_CardExtensionTriggerDelayedInsert()
    begin
        C.Start('H1.CX1');
        C.Check('X.I.-.C', 'v!E9 C!E9 {XI Cl}2a,3a, s=closed');
        C.Check('Y.I.-.C', 'v!E9 C!E9 {XI Ti Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.-.X', 'v=2/a/ {XI Ti Cl}1b,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_CardExtensionTriggerDelayedInsert_More()
    begin
        C.Start('H1.CX1');
        C.Check('Y.I.-.A', 'v=1/b/ {XI Ti A Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.E.A', 'E!Ex v=2/b/ {XI Ti XM Tm A Cl}2b,3a, s=closed');
        C.Check('Y.I.E.C', 'E!Ex v!E9 C!E9 {XI Ti XM Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.E.X', 'E!Ex v=3/a/ {XI Ti XM Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.EA.A', 'E!Ex v=2/a/ {XI Ti A Cl}2a,3a, s=closed');
        C.Check('Y.I.EA.C', 'E!Ex v!E9 C!E9 {XI Ti Cl}2a,3a, s=closed');
        C.Check('Y.I.EA.X', 'E!Ex v=2/a/ {XI Ti Cl}2a,3a, s=closed');
        C.Check('X.I.EA.A', 'E!Ex v=2/a/ {XI A Cl}2a,3a, s=closed');
        C.Check('X.I.VA.X', 'V!Eb X=No v=1/b/ {XI}2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_ListNamedTrigger()
    begin
        C.Start('H1.LN0');
        C.Check('N.I.EA.C', 'n!E1 E!Ea v!E9 C!E9 {I M Tm}2a,3a, s=closed');
        C.Check('N.M.-.A', 'v=1/a/ {M A Cl}1a,2a,3a, s=closed');
        C.Check('N.M.-.C', 'v!E9 C!E9 {M Cl}1a,2a,3a, s=closed');
        C.Check('N.M.-.X', 'v=2/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.M.E.A N.M.EA.A', 'E!Ex v=1/a/ {M A Cl}1a,2a,3a, s=closed');
        C.Check('N.M.E.C N.M.EA.C', 'E!Ex v!E9 C!E9 {M Cl}1a,2a,3a, s=closed');
        C.Check('N.M.E.X N.M.EA.X', 'E!Ex v=2/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('Y.I.-.A', 'v=1/b/ {I Ti M Tm A Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.-.C', 'v!E9 C!E9 {I Ti M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.EA.A', 'E!Ex v=1// {I Ti M Tm A Cl}1,2a,3a, s=closed');
        C.Check('Y.I.EA.C', 'E!Ex v!E9 C!E9 {I Ti M Tm Cl}1,2a,3a, s=closed');
        C.Check('Y.I.V.A', 'V!Eb v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.I.VA.A', 'V!Eb v=1/b/ {I Ti}1,2a,3a, s=closed');
        C.Check('Y.I.W.A', 'W!Eb v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.M.-.A', 'v=1/b/ {M Tm A Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.-.C', 'v!E9 C!E9 {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.-.X', 'v=2/a/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.E.A', 'E!Ex v=1/b/ {M Tm A Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.E.C', 'E!Ex v!E9 C!E9 {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.E.X', 'E!Ex v=2/a/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.M.EA.A', 'E!Ex v=1/a/ {M Tm A Cl}1a,2a,3a, s=closed');
        C.Check('Y.M.EA.C', 'E!Ex v!E9 C!E9 {M Tm Cl}1a,2a,3a, s=closed');
        C.Check('Y.M.EA.X', 'E!Ex v=2/a/ {M Tm Cl}1a,2a,3a, s=closed');
        C.Check('N.M.W.A', 'W!Eb v=1/b/ {}1a,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_ListNamedTrigger_More()
    begin
        C.Start('H1.LN0');
        C.Check('Y.I.-.X', 'v=0// {Cl Cl Cl Cl Cl Cl Cl Cl I Ti M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.B.A', 'V!Eb E!Ea v=1/b/ {I Ti}2a,3a, s=closed');
        C.Check('Y.I.B.C', 'V!Eb E!Ea v!E9 C!E9 {I Ti}2a,3a, s=closed');
        C.Check('Y.I.E.A', 'E!Ex v=2/b/ {I Ti M Tm A Cl}2b,3a, s=closed');
        C.Check('Y.I.E.C', 'E!Ex v!E9 C!E9 {I Ti M Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.E.X', 'E!Ex v=3/a/ {I Ti M Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.EA.X', 'E!Ex v=0// {I Ti M Tm Cl}1,2a,3a, s=closed');
        C.Check('Y.I.V.C', 'V!Eb v!E9 C!E9 {I Ti}2a,3a, s=closed');
        C.Check('Y.I.VA.C', 'V!Eb v!E9 C!E9 {I Ti}1,2a,3a, s=closed');
        C.Check('Y.I.W.C', 'W!Eb v!E9 C!E9 {I Ti}2a,3a, s=closed');
        C.Check('Y.M.V.X', 'V!Eb X=No v=1/b/ {}1a,2a,3a, s=closed');
        C.Check('N.M.B.A', 'V!Eb E!Ea v=1/b/ {}1a,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_ListNamedTriggerDelayedInsert()
    begin
        C.Start('H1.LN1');
        C.Check('N.I.-.C', 'v!E9 C!E9 {I Cl}2a,3a, s=closed');
        C.Check('Y.I.-.C', 'v!E9 C!E9 {I Ti Cl}1b,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_ListNamedTriggerDelayedInsert_More()
    begin
        C.Start('H1.LN1');
        C.Check('Y.I.-.A', 'v=1/b/ {I Ti A Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.-.X', 'v=0// {I Ti Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.E.A', 'E!Ex v=2/b/ {I Ti M Tm A Cl}2b,3a, s=closed');
        C.Check('Y.I.E.C', 'E!Ex v!E9 C!E9 {I Ti M Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.E.X', 'E!Ex v=3/a/ {I Ti M Tm Cl}2b,3a, s=closed');
        C.Check('Y.I.EA.A', 'E!Ex v=2/a/ {I Ti A Cl}2a,3a, s=closed');
        C.Check('Y.I.EA.C', 'E!Ex v!E9 C!E9 {I Ti Cl}2a,3a, s=closed');
        C.Check('Y.I.EA.X', 'E!Ex v=0// {I Ti Cl}2a,3a, s=closed');
        C.Check('N.I.W.X', 'W!Eb X=No v=1/b/ {I}2a,3a, s=closed');
        C.Check('N.I.B.A', 'V!Eb E!Ea v=1/b/ {I Cl}2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_ListExtensionTrigger()
    begin
        C.Start('H1.LX0');
        C.Check('X.M.EA.A', 'E!Ex v=1/a/ {XM A Cl}1a,2a,3a, s=closed');
        C.Check('X.I.EA.C', 'n!E1 E!Ea v!E9 C!E9 {XI XM Tm}2a,3a, s=closed');
        C.Check('Y.I.V.A', 'V!Eb v=1/b/ {XI Ti}2a,3a, s=closed');
        C.Check('Y.I.VA.A', 'V!Eb v=1/b/ {XI Ti}1,2a,3a, s=closed');
        C.Check('Y.I.W.A', 'W!Eb v=1/b/ {XI Ti}2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_ListExtensionTrigger_More()
    begin
        C.Start('H1.LX0');
        C.Check('X.I.V.A', 'V!Eb v=1/b/ {XI}2a,3a, s=closed');
        C.Check('X.I.W.A', 'W!Eb v=1/b/ {XI}2a,3a, s=closed');
        C.Check('X.I.B.X', 'V!Eb E!Ea X=No v=1/b/ {XI}2a,3a, s=closed');
        C.Check('Y.I.-.X', 'v=0// {Cl Cl Cl Cl Cl Cl Cl Cl XI Ti XM Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.I.EA.X', 'E!Ex v=0// {XI Ti XM Tm Cl}1,2a,3a, s=closed');
        C.Check('X.I.-.A', 'n!E1 v=1/b/ {XI XM Tm}2a,3a, s=closed');
        C.Check('X.I.B.C', 'V!Eb E!Ea v!E9 C!E9 {XI}2a,3a, s=closed');
        C.Check('X.I.E.X', 'E!Ex v=3/a/ {XI XM Tm Cl}2b,3a, s=closed');
        C.Check('X.I.EA.A', 'n!E1 E!Ea v=1/b/ {XI XM Tm}2a,3a, s=closed');
        C.Check('X.I.V.C', 'V!Eb v!E9 C!E9 {XI}2a,3a, s=closed');
        C.Check('X.I.VA.A', 'n!E1 V!Eb v=1/b/ {XI}2a,3a, s=closed');
        C.Check('X.I.W.C', 'W!Eb v!E9 C!E9 {XI}2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_ListExtensionTriggerDelayedInsert()
    begin
        C.Start('H1.LX1');
        C.Check('X.I.-.C', 'v!E9 C!E9 {XI Cl}2a,3a, s=closed');
        C.Check('Y.I.-.C', 'v!E9 C!E9 {XI Ti Cl}1b,2a,3a, s=closed');
    end;

    [Test]
    procedure RaiseFirst_ListExtensionTriggerDelayedInsert_More()
    begin
        C.Start('H1.LX1');
        C.Check('X.I.B.X', 'V!Eb E!Ea X=No v=1/b/ {XI}2a,3a, s=closed');
        C.Check('X.I.E.A', 'E!Ex v=2/b/ {XI XM Tm A Cl}2b,3a, s=closed');
    end;

    // H2: the insert is vetoed because the test typed a stored key, then more writes follow.
    [Test]
    procedure KeyTaken_CardNamedTrigger()
    begin
        C.Start('H2.CN0');
        C.Check('Y.EN.p Y.ON.p', 'v=2// n!Ee v=2/b/ S!Ek v=2/b/ {I Ti}2a,3a, s=closed');
        C.Check('E.EN.p', 'v=2// v=2/b/ v=2/b/c {I M Tm Cl}2b+c,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_CN0')]
    procedure KeyTaken_CardNamedTrigger_RunModal()
    begin
        C.Start('H2.CN0');
        C.Check('E.MD.n', 'v=2// md!Ea {I M Tm Cl}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_CN0')]
    procedure KeyTaken_CardNamedTrigger_PageRun()
    begin
        C.Start('H2.CN0');
        C.Check('N.PR.n N.PR.s V.PR.n V.PR.s', 'v=2// pr!Ea {I M Tm Cl}2a,3a, s=closed');
        C.Check('Y.PR.n', 'v=2// n!Ee v=2/b/ pr!Ek {I Ti}2a,3a, s=closed');
        C.Check('Y.PR.p', 'v=2// pr!Ee {I Ti}2a,3a, s=closed');
        C.Check('Y.PR.s', 'v=2// n!Ee v=2/b/ S!Ek v=2/b/ {I Ti}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_CardNamedTriggerDelayedInsert()
    begin
        C.Start('H2.CN1');
        C.Check('N.EN.p N.ON.p V.EN.p V.ON.p E.EN.p', 'v=2// v=2/b/ v=2/b/c {I Cl}2a,3a, s=closed');
        C.Check('Y.EN.p Y.ON.p', 'v=2// v=2/b/ v=2/b/c C!Ew {I Ti}2a,3a, s=open');
    end;

    [Test]
    [HandlerFunctions('M_CN1')]
    procedure KeyTaken_CardNamedTriggerDelayedInsert_RunModal()
    begin
        C.Start('H2.CN1');
        C.Check('Y.MD.p', 'v=2// v=2/b/ v=2/b/c md!Ew {I Ti I Ti}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_CN1')]
    procedure KeyTaken_CardNamedTriggerDelayedInsert_PageRun()
    begin
        C.Start('H2.CN1');
        C.Check('N.PR.p V.PR.p', 'v=2// v=2/b/ v=2/b/c {I Cl}2a,3a, s=closed');
        C.Check('Y.PR.p', 'v=2// v=2/b/ v=2/b/c pr!Ew {I Ti I Ti}2a,3a, s=closed');
        C.Check('N.PR.s', 'v=2// pr!Ea {I Cl}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_CardExtensionTrigger()
    begin
        C.Start('H2.CX0');
        C.Check('X.EN.p X.ON.p', 'v=2// v=2/b/ v=2/b/c {XI XM Tm Cl}2b+c,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_CX0')]
    procedure KeyTaken_CardExtensionTrigger_RunModal()
    begin
        C.Start('H2.CX0');
        C.Check('X.MD.n', 'v=2// md!Ea {XI XM Tm Cl}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_CX0')]
    procedure KeyTaken_CardExtensionTrigger_PageRun()
    begin
        C.Start('H2.CX0');
        C.Check('X.PR.n X.PR.s', 'v=2// pr!Ea {XI XM Tm Cl}2a,3a, s=closed');
        C.Check('X.PR.p', 'v=2// v=2/b/ v=2/b/c {XI XM Tm Cl}2b+c,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_CardExtensionTriggerDelayedInsert()
    begin
        C.Start('H2.CX1');
        C.Check('X.EN.p X.ON.p', 'v=2// v=2/b/ v=2/b/c {XI Cl}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_CX1')]
    procedure KeyTaken_CardExtensionTriggerDelayedInsert_RunModal()
    begin
        C.Start('H2.CX1');
        C.Check('X.MD.p', 'v=2// v=2/b/ v=2/b/c md!Er {XI Cl}2a,3a, s=closed');
        C.Check('X.MD.n', 'v=2// md!Ea {XI Cl}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_CX1')]
    procedure KeyTaken_CardExtensionTriggerDelayedInsert_PageRun()
    begin
        C.Start('H2.CX1');
        C.Check('X.PR.p', 'v=2// v=2/b/ v=2/b/c {XI Cl}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_ListNamedTrigger()
    begin
        C.Start('H2.LN0');
        C.Check('Y.EN.p Y.ON.p', 'v=2// n!Ee v=2/b/ S!Ek v=2/b/ {I Ti}2a,3a, s=closed');
        C.Check('V.ON.p', 'v=2// v=2/b/ v=2/b/c {I M Tm Cl}2b+c,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_LN0')]
    procedure KeyTaken_ListNamedTrigger_RunModal()
    begin
        C.Start('H2.LN0');
        C.Check('E.MD.n', 'v=2// md!Ea {I M Tm Cl}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_LN0')]
    procedure KeyTaken_ListNamedTrigger_PageRun()
    begin
        C.Start('H2.LN0');
        C.Check('N.PR.n N.PR.s V.PR.n V.PR.s', 'v=2// pr!Ea {I M Tm Cl}2a,3a, s=closed');
        C.Check('Y.PR.n', 'v=2// n!Ee v=2/b/ pr!Ek {I Ti}2a,3a, s=closed');
        C.Check('Y.PR.p', 'v=2// pr!Ee {I Ti}2a,3a, s=closed');
        C.Check('Y.PR.s', 'v=2// n!Ee v=2/b/ S!Ek v=2/b/ {I Ti}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_ListNamedTriggerDelayedInsert()
    begin
        C.Start('H2.LN1');
        C.Check('N.EN.p N.ON.p V.EN.p V.ON.p E.ON.p', 'v=2// v=2/b/ v=2/b/c {I Cl}2a,3a, s=closed');
        C.Check('Y.EN.p Y.ON.p', 'v=2// v=2/b/ v=2/b/c C!Ew {I Ti}2a,3a, s=open');
    end;

    [Test]
    [HandlerFunctions('M_LN1')]
    procedure KeyTaken_ListNamedTriggerDelayedInsert_RunModal()
    begin
        C.Start('H2.LN1');
        C.Check('N.MD.p', 'v=2// v=2/b/ v=2/b/c md!Er {I Cl}2a,3a, s=closed');
        C.Check('V.MD.n', 'v=2// md!Ea {I Cl}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_LN1')]
    procedure KeyTaken_ListNamedTriggerDelayedInsert_PageRun()
    begin
        C.Start('H2.LN1');
        C.Check('N.PR.p V.PR.p', 'v=2// v=2/b/ v=2/b/c {I Cl}2a,3a, s=closed');
        C.Check('Y.PR.p', 'v=2// v=2/b/ v=2/b/c pr!Ew {I Ti I Ti}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_ListExtensionTrigger()
    begin
        C.Start('H2.LX0');
        C.Check('X.EN.p X.ON.p', 'v=2// v=2/b/ v=2/b/c {XI XM Tm Cl}2b+c,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_LX1')]
    procedure KeyTaken_ListExtensionTriggerDelayedInsert_RunModal()
    begin
        C.Start('H2.LX1');
        C.Check('X.MD.p', 'v=2// v=2/b/ v=2/b/c md!Er {XI Cl}2a,3a, s=closed');
        C.Check('X.MD.n', 'v=2// md!Ea {XI Cl}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_ListPartNamedTrigger()
    begin
        C.Start('H2.PN0');
        C.Check('E.ON.p N.ON.p V.ON.p Y.ON.p', 'v=2/a/ v=2/b/ v=2/b/c {M Tm Cl}2b+c,3a, s=closed');
        C.Check('Y.EN.p', 'v=2// n!Ee v=2/b/ S!Ek v=2/b/ {I Ti}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_PN0')]
    procedure KeyTaken_ListPartNamedTrigger_RunModal()
    begin
        C.Start('H2.PN0');
        C.Check('E.MD.n', 'v=2// md!Ea {I M Tm Cl}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_PN0')]
    procedure KeyTaken_ListPartNamedTrigger_PageRun()
    begin
        C.Start('H2.PN0');
        C.Check('N.PR.s', 'v=2// pr!Ea {I M Tm Cl}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_ListPartNamedTriggerDelayedInsert()
    begin
        C.Start('H2.PN1');
        C.Check('E.ON.p N.ON.p V.ON.p Y.ON.p', 'v=2/a/ v=2/b/ v=2/b/c {M Tm Cl}2b+c,3a, s=closed');
        C.Check('N.EN.p V.EN.p', 'v=2// v=2/b/ v=2/b/c {I Cl}2a,3a, s=closed');
        C.Check('Y.EN.p', 'v=2// v=2/b/ v=2/b/c C!Ew {I Ti}2a,3a, s=open');
    end;

    [Test]
    [HandlerFunctions('M_PN1')]
    procedure KeyTaken_ListPartNamedTriggerDelayedInsert_RunModal()
    begin
        C.Start('H2.PN1');
        C.Check('N.MD.p', 'v=2// v=2/b/ v=2/b/c md!Er {I Cl}2a,3a, s=closed');
        C.Check('Y.MD.n', 'v=2// md!Ea {I Ti}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_PN1')]
    procedure KeyTaken_ListPartNamedTriggerDelayedInsert_PageRun()
    begin
        C.Start('H2.PN1');
        C.Check('E.PR.p', 'v=2// v=2/b/ v=2/b/c {I Cl}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_ListPartExtensionTrigger()
    begin
        C.Start('H2.PX0');
        C.Check('X.EN.p', 'v=2// v=2/b/ v=2/b/c {XI XM Tm Cl}2b+c,3a, s=closed');
        C.Check('X.ON.p', 'v=2/a/ v=2/b/ v=2/b/c {XM Tm Cl}2b+c,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_PX0')]
    procedure KeyTaken_ListPartExtensionTrigger_RunModal()
    begin
        C.Start('H2.PX0');
        C.Check('X.MD.n', 'v=2// md!Ea {XI XM Tm Cl}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_ListPartExtensionTriggerDelayedInsert()
    begin
        C.Start('H2.PX1');
        C.Check('X.EN.p', 'v=2// v=2/b/ v=2/b/c {XI Cl}2a,3a, s=closed');
        C.Check('X.ON.p', 'v=2/a/ v=2/b/ v=2/b/c {XM Tm Cl}2b+c,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_PX1')]
    procedure KeyTaken_ListPartExtensionTriggerDelayedInsert_RunModal()
    begin
        C.Start('H2.PX1');
        C.Check('X.MD.p', 'v=2// v=2/b/ v=2/b/c md!Er {XI Cl}2a,3a, s=closed');
        C.Check('X.MD.n', 'v=2// md!Ea {XI Cl}2a,3a, s=closed');
    end;

    [ModalPageHandler] procedure M_CN0(var T: TestPage "PTA V4 CN0") var St: Codeunit "PTA V4 Step"; begin St.RunCN0(T); end;
    [ModalPageHandler] procedure M_CN1(var T: TestPage "PTA V4 CN1") var St: Codeunit "PTA V4 Step"; begin St.RunCN1(T); end;
    [ModalPageHandler] procedure M_CX0(var T: TestPage "PTA V4 CX0") var St: Codeunit "PTA V4 Step"; begin St.RunCX0(T); end;
    [ModalPageHandler] procedure M_CX1(var T: TestPage "PTA V4 CX1") var St: Codeunit "PTA V4 Step"; begin St.RunCX1(T); end;
    [ModalPageHandler] procedure M_LN0(var T: TestPage "PTA V4 LN0") var St: Codeunit "PTA V4 Step"; begin St.RunLN0(T); end;
    [ModalPageHandler] procedure M_LN1(var T: TestPage "PTA V4 LN1") var St: Codeunit "PTA V4 Step"; begin St.RunLN1(T); end;
    [ModalPageHandler] procedure M_LX1(var T: TestPage "PTA V4 LX1") var St: Codeunit "PTA V4 Step"; begin St.RunLX1(T); end;
    [ModalPageHandler] procedure M_PN0(var T: TestPage "PTA V4 PN0") var St: Codeunit "PTA V4 Step"; begin St.RunPN0(T); end;
    [ModalPageHandler] procedure M_PN1(var T: TestPage "PTA V4 PN1") var St: Codeunit "PTA V4 Step"; begin St.RunPN1(T); end;
    [ModalPageHandler] procedure M_PX0(var T: TestPage "PTA V4 PX0") var St: Codeunit "PTA V4 Step"; begin St.RunPX0(T); end;
    [ModalPageHandler] procedure M_PX1(var T: TestPage "PTA V4 PX1") var St: Codeunit "PTA V4 Step"; begin St.RunPX1(T); end;
    [PageHandler] procedure P_CN0(var T: TestPage "PTA V4 CN0") var St: Codeunit "PTA V4 Step"; begin St.RunCN0(T); end;
    [PageHandler] procedure P_CN1(var T: TestPage "PTA V4 CN1") var St: Codeunit "PTA V4 Step"; begin St.RunCN1(T); end;
    [PageHandler] procedure P_CX0(var T: TestPage "PTA V4 CX0") var St: Codeunit "PTA V4 Step"; begin St.RunCX0(T); end;
    [PageHandler] procedure P_CX1(var T: TestPage "PTA V4 CX1") var St: Codeunit "PTA V4 Step"; begin St.RunCX1(T); end;
    [PageHandler] procedure P_LN0(var T: TestPage "PTA V4 LN0") var St: Codeunit "PTA V4 Step"; begin St.RunLN0(T); end;
    [PageHandler] procedure P_LN1(var T: TestPage "PTA V4 LN1") var St: Codeunit "PTA V4 Step"; begin St.RunLN1(T); end;
    [PageHandler] procedure P_PN0(var T: TestPage "PTA V4 PN0") var St: Codeunit "PTA V4 Step"; begin St.RunPN0(T); end;
    [PageHandler] procedure P_PN1(var T: TestPage "PTA V4 PN1") var St: Codeunit "PTA V4 Step"; begin St.RunPN1(T); end;

    // H3: the modify of row 1 is vetoed, then the test moves away and back.
    [Test]
    procedure MoveBack_CardNamedTrigger()
    begin
        C.Start('H3.CN0');
        C.Check('E.7 N.7', 'v=2/a/ v=2/d/ v=1/a/ v=2/d/ {M M Tm Cl}1a,2d,3a, s=closed');
        C.Check('N.1 N.3 N.6 E.1 E.3 E.6', 'v=2/a/ v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.10 E.10', 'v=2/a/ v=1/a/ v=2/a/z {M Cl}1a,2a+z,3a, s=closed');
        C.Check('N.11 N.4 E.11 E.4', 'v=3/a/ v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.12 E.12', 'v=1/a/ v=2/a/ v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.13 E.13', 'v=2/a/ v=3/a/ X=No v=3/a/ v=2/a/ v=1/a/ P=No v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.14 E.14', 'v=2/a/ v=1/a/ v=2/a/ v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.2 E.2', 'v=2/a/ v=3/a/ v=2/a/ v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.5 E.5', 'v=3/a/ v=2/a/ v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.8 E.8', 'v=2/a/ v=2/d/ v=1/a/ v=2/a/ {M M Cl}1a,2a,3a, s=closed');
        C.Check('N.9 E.9', 'v=2/a/ v=1/a/z {M Cl}1a+z,2a,3a, s=closed');
        C.Check('Y.1 Y.3 Y.6', 'v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.10', 'v=2/a/ v=1/b/ v=2/a/z {M Tm Cl}1b,2a+z,3a, s=closed');
        C.Check('Y.11 Y.4', 'v=3/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.12', 'v=1/b/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.13', 'v=2/a/ v=3/a/ X=No v=3/a/ v=2/a/ v=1/b/ P=No v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.14', 'v=2/a/ v=1/b/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.2', 'v=2/a/ v=3/a/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.5', 'v=3/a/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.7 Y.8', 'v=2/a/ v=2/d/ v=1/b/ v=2/d/ {M Tm M Tm Cl}1b,2d,3a, s=closed');
        C.Check('Y.9', 'v=2/a/ v=1/b/z {M Tm Cl}1b+z,2a,3a, s=closed');
    end;

    [Test]
    procedure MoveBack_ListNamedTrigger()
    begin
        C.Start('H3.LN0');
        C.Check('Y.1 Y.3 Y.6', 'v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.11 Y.4', 'v=3/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.12', 'v=1/b/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.13', 'v=2/a/ v=3/a/ v=0// v=3/a/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.14', 'v=2/a/ v=1/b/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.2', 'v=2/a/ v=3/a/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.5', 'v=3/a/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.7 Y.8', 'v=2/a/ v=2/d/ v=1/b/ v=2/d/ {M Tm M Tm Cl}1b,2d,3a, s=closed');
    end;

    [Test]
    procedure MoveBack_ListNamedTrigger_More()
    begin
        C.Start('H3.LN0');
        C.Check('E.7 N.7', 'v=2/a/ v=2/d/ v=1/b/ v=2/d/ {M M Tm Cl}1a,2d,3a, s=closed');
        C.Check('N.11 N.4 E.11 E.4', 'v=3/a/ v=1/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.12 E.12', 'v=1/b/ v=2/a/ v=1/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.5 E.5', 'v=3/a/ v=2/a/ v=1/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.6 N.1 N.3 E.1 E.3 E.6', 'v=2/a/ v=1/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.8 E.8', 'v=2/a/ v=2/d/ v=1/b/ v=2/d/ {M M Cl}1a,2a,3a, s=closed');
        C.Check('Y.10', 'v=2/a/ v=1/b/ v=2/a/ {M Tm Cl}1b,2a+z,3a, s=closed');
        C.Check('Y.9', 'v=2/a/ v=1/b/ {M Tm Cl}1b+z,2a,3a, s=closed');
        C.Check('N.10 E.10', 'v=2/a/ v=1/b/ v=2/a/ {M Cl}1a,2a+z,3a, s=closed');
        C.Check('N.13 E.13', 'v=2/a/ v=3/a/ v=0// v=3/a/ v=2/a/ v=1/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.14 E.14', 'v=2/a/ v=1/b/ v=2/a/ v=1/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.2 E.2', 'v=2/a/ v=3/a/ v=2/a/ v=1/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.9 E.9', 'v=2/a/ v=1/b/ {M Cl}1a+z,2a,3a, s=closed');
    end;

    // H4: the modify of row 2 is vetoed, then one other page call.
    [Test]
    procedure CallAfterVeto_CardNamedTrigger()
    begin
        C.Start('H4.CN0');
        SameOnEveryPage();
        C.Check('N.A E.A', 'v=2/a/ {M A Cl}1a,2a,3a, s=closed');
        C.Check('E.K', 'v!E9 C!E9 {M Cl}1a,2a,3a, s=closed');
        C.Check('E.P E.Q', 'v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('E.G3 E.L E.R3 E.X', 'v=3/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('E.Z', 'v=2/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('E.w', 'v=0// {M Cl}1a,2a,3a, s=closed');
    end;

    [Test]
    procedure CallAfterVeto_ListNamedTrigger()
    begin
        C.Start('H4.LN0');
        SameOnEveryPage();
        C.Check('N.A', 'v=2/a/ {M A Cl}1a,2a,3a, s=closed');
        C.Check('E.C', 'v!E9 C!E9 {M Cl}1a,2a,3a, s=closed');
    end;

    [Test]
    procedure CallAfterVeto_ListPartNamedTrigger()
    begin
        C.Start('H4.PN0');
        SameOnEveryPage();
        C.Check('N.A', 'v=2/a/ {M A Cl}1a,2a,3a, s=closed');
        C.Check('E.F', 'v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('Y.h', 'v=2/b/ {M Tm Cl}1a,2b,3a, s=closed');
    end;

    [Test]
    procedure CallAfterVeto_ListPartNamedTrigger_HostCalls()
    begin
        C.Start('H4.PN0');
        C.Check('N.a E.a', 'v=2/a/ {M HA Cl}1a,2a,3a, s=closed');
        C.Check('N.h E.h', 'v=2/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('Y.a', 'v=2/b/ {M Tm HA Cl}1a,2b,3a, s=closed');
    end;

    // The cells that have the same result on the card, the list and the list part.
    local procedure SameOnEveryPage()
    begin
        C.Check('N.C N.K', 'v!E9 C!E9 {M Cl}1a,2a,3a, s=closed');
        C.Check('N.F N.P N.Q', 'v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.G3 N.L N.R3 N.X', 'v=3/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.Z', 'v=2/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.w', 'v=0// {M Cl}1a,2a,3a, s=closed');
        C.Check('Y.A', 'v=2/b/ {M Tm A Cl}1a,2b,3a, s=closed');
        C.Check('Y.C Y.K', 'v!E9 C!E9 {M Tm Cl}1a,2b,3a, s=closed');
        C.Check('Y.F Y.P Y.Q', 'v=1/a/ {M Tm Cl}1a,2b,3a, s=closed');
        C.Check('Y.G3 Y.L Y.R3 Y.X', 'v=3/a/ {M Tm Cl}1a,2b,3a, s=closed');
        C.Check('Y.Z', 'v=2/b/ {M Tm Cl}1a,2b,3a, s=closed');
        C.Check('Y.w', 'v=0// {M Tm Cl}1a,2b,3a, s=closed');
    end;
}
