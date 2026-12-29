// H1 of PageTriggerVetoState.al: a page call raises first, then the write. The test names give the page and its trigger;
// ...More holds further cells of the same page.
codeunit 81910 "PTA V4 Raise Tests"
{
    Subtype = Test;

    var
        C: Codeunit "PTA V4 Run";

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
}
