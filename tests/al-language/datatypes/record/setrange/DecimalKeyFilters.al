// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setrange-method
// Scope: in-scope
// Fixtures used: local tables REC DecKeyOps Pk, Comp and Uq (DecimalKeyOps.al), Probe Observer (69160)
// Probe: written against BC 29.0, observed on BC 27.5, 28.5 and 29.0 (local observation).
// SetRange/SetFilter on a Decimal key field with a value of more than 20 places (0.00012345678901234567891 and others) and one of exactly 20,
// read by Count, FindFirst, FindLast and IsEmpty. Facts, equal on BC 27.5, 28.5 and 29.0:
// - Count and IsEmpty see the rows the converted value selects, as for Insert (see DecimalKeyOps.al); <, >, <=, >=, <> and ranges follow the same conversion.
// - The primary key field alone (REC DecKeyOps Pk): FindFirst, FindLast, FindSet and Find after SetRange(Dc, 0.00012345678901234567891) find no row
//   while Count() is 1; the same read with the 20-place value, or with a value that converts to a stored row after the carry (...567999), finds it.
//   FilterReads_Pk_* records the reads per search mode.
// - A composite primary key (REC DecKeyOps Comp) and a unique secondary key (REC DecKeyOps Uq) find the row.
// - Platform: measured on local Business Central containers on Linux (the build the corpus CI legs use), not on Windows. That Count() is 1 while
//   FindFirst, FindLast, FindSet and Find find no row on the primary key field alone (FilterReads_Pk_Over20, _Over20CutsToTiny and
//   _Over20CutsToZero) is not yet confirmed on Windows: it needs the Windows nightly run before the runner serves it.
// BC versions: 27, 28, 29
// local object: shares the tables of DecimalKeyOps.al.

// SetRange and SetFilter on a Decimal primary key field and on a unique-key field.
codeunit 64684 "REC DecKeyOps Filters"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure SeedPk()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        R.DeleteAll();
        Clear(R);
        R.Dc := 0;
        R.Info := 'lo';
        R.Insert();
        Clear(R);
        R.Dc := 0.00000000000000000001;
        R.Info := 'tiny';
        R.Insert();
        Clear(R);
        R.Dc := 0.00012345678901234567891;
        R.Info := 'target';
        R.Insert();
        Clear(R);
        R.Dc := 0.00012345678901234568;
        R.Info := 'next';
        R.Insert();
        Clear(R);
        R.Dc := 1;
        R.Info := 'one';
        R.Insert();
    end;

    local procedure InfosPk(): Text
    var
        R: Record "REC DecKeyOps Pk";
        Result: Text;
    begin
        if R.FindSet() then
            repeat
                Result += R.Info + ',';
            until R.Next() = 0;
        exit(Result);
    end;

    local procedure SummaryPk(var R: Record "REC DecKeyOps Pk"): Text
    var
        First: Text;
        Last: Text;
    begin
        First := '-';
        Last := '-';
        if R.FindFirst() then
            First := R.Info;
        if R.FindLast() then
            Last := R.Info;
        exit(Format(R.Count()) + '|' + First + '|' + Last + '|' + Format(R.IsEmpty()));
    end;

    local procedure SeedComp()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        R.DeleteAll();
        Clear(R);
        R.Grp := 1;
        R.Dc := 0;
        R.Info := 'lo';
        R.Insert();
        Clear(R);
        R.Grp := 1;
        R.Dc := 0.00000000000000000001;
        R.Info := 'tiny';
        R.Insert();
        Clear(R);
        R.Grp := 1;
        R.Dc := 0.00012345678901234567891;
        R.Info := 'target';
        R.Insert();
        Clear(R);
        R.Grp := 1;
        R.Dc := 0.00012345678901234568;
        R.Info := 'next';
        R.Insert();
        Clear(R);
        R.Grp := 1;
        R.Dc := 1;
        R.Info := 'one';
        R.Insert();
    end;

    local procedure InfosComp(): Text
    var
        R: Record "REC DecKeyOps Comp";
        Result: Text;
    begin
        if R.FindSet() then
            repeat
                Result += R.Info + ',';
            until R.Next() = 0;
        exit(Result);
    end;

    local procedure SummaryComp(var R: Record "REC DecKeyOps Comp"): Text
    var
        First: Text;
        Last: Text;
    begin
        First := '-';
        Last := '-';
        if R.FindFirst() then
            First := R.Info;
        if R.FindLast() then
            Last := R.Info;
        exit(Format(R.Count()) + '|' + First + '|' + Last + '|' + Format(R.IsEmpty()));
    end;

    local procedure SeedUq()
    var
        R: Record "REC DecKeyOps Uq";
    begin
        R.DeleteAll();
        Clear(R);
        R.Id := 1;
        R.Dc := 0;
        R.Info := 'lo';
        R.Insert();
        Clear(R);
        R.Id := 2;
        R.Dc := 0.00000000000000000001;
        R.Info := 'tiny';
        R.Insert();
        Clear(R);
        R.Id := 3;
        R.Dc := 0.00012345678901234567891;
        R.Info := 'target';
        R.Insert();
        Clear(R);
        R.Id := 4;
        R.Dc := 0.00012345678901234568;
        R.Info := 'next';
        R.Insert();
        Clear(R);
        R.Id := 5;
        R.Dc := 1;
        R.Info := 'one';
        R.Insert();
    end;

    local procedure InfosUq(): Text
    var
        R: Record "REC DecKeyOps Uq";
        Result: Text;
    begin
        if R.FindSet() then
            repeat
                Result += R.Info + ',';
            until R.Next() = 0;
        exit(Result);
    end;

    local procedure SummaryUq(var R: Record "REC DecKeyOps Uq"): Text
    var
        First: Text;
        Last: Text;
    begin
        First := '-';
        Last := '-';
        if R.FindFirst() then
            First := R.Info;
        if R.FindLast() then
            Last := R.Info;
        exit(Format(R.Count()) + '|' + First + '|' + Last + '|' + Format(R.IsEmpty()));
    end;

    local procedure Scaled(Amount: Decimal): Text
    begin
        if (Amount >= 1) or (Amount <= -1) then
            exit(Format(Amount, 0, 9));
        exit(Format((Amount * 100000000000000.0) * 10000.0, 0, 9));
    end;

    [Test]
    procedure Filter_Pk_Over20()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        R.SetRange(Dc, 0.00012345678901234567891);
        Observer.Observe('range', SummaryPk(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.00012345678901234567891);
        Observer.Observe('eq', SummaryPk(R));
        R.SetFilter(Dc, '<%1', 0.00012345678901234567891);
        Observer.Observe('lt', SummaryPk(R));
        R.SetFilter(Dc, '>%1', 0.00012345678901234567891);
        Observer.Observe('gt', SummaryPk(R));
        R.SetFilter(Dc, '<=%1', 0.00012345678901234567891);
        Observer.Observe('le', SummaryPk(R));
        R.SetFilter(Dc, '>=%1', 0.00012345678901234567891);
        Observer.Observe('ge', SummaryPk(R));
        R.SetFilter(Dc, '<>%1', 0.00012345678901234567891);
        Observer.Observe('ne', SummaryPk(R));
        Observer.Expect('range', '1|-|-|No');
        Observer.Expect('eq', '1|-|-|No');
        Observer.Expect('lt', '2|lo|tiny|No');
        Observer.Expect('gt', '2|next|one|No');
        Observer.Expect('le', '3|lo|target|No');
        Observer.Expect('ge', '3|target|one|No');
        Observer.Expect('ne', '4|lo|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Pk_Exact20()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        R.SetRange(Dc, 0.00012345678901234567);
        Observer.Observe('range', SummaryPk(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.00012345678901234567);
        Observer.Observe('eq', SummaryPk(R));
        R.SetFilter(Dc, '<%1', 0.00012345678901234567);
        Observer.Observe('lt', SummaryPk(R));
        R.SetFilter(Dc, '>%1', 0.00012345678901234567);
        Observer.Observe('gt', SummaryPk(R));
        R.SetFilter(Dc, '<=%1', 0.00012345678901234567);
        Observer.Observe('le', SummaryPk(R));
        R.SetFilter(Dc, '>=%1', 0.00012345678901234567);
        Observer.Observe('ge', SummaryPk(R));
        R.SetFilter(Dc, '<>%1', 0.00012345678901234567);
        Observer.Observe('ne', SummaryPk(R));
        Observer.Expect('range', '1|target|target|No');
        Observer.Expect('eq', '1|target|target|No');
        Observer.Expect('lt', '2|lo|tiny|No');
        Observer.Expect('gt', '2|next|one|No');
        Observer.Expect('le', '3|lo|target|No');
        Observer.Expect('ge', '3|target|one|No');
        Observer.Expect('ne', '4|lo|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Pk_Over20OtherTail()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        R.SetRange(Dc, 0.00012345678901234567999);
        Observer.Observe('range', SummaryPk(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.00012345678901234567999);
        Observer.Observe('eq', SummaryPk(R));
        R.SetFilter(Dc, '<%1', 0.00012345678901234567999);
        Observer.Observe('lt', SummaryPk(R));
        R.SetFilter(Dc, '>%1', 0.00012345678901234567999);
        Observer.Observe('gt', SummaryPk(R));
        R.SetFilter(Dc, '<=%1', 0.00012345678901234567999);
        Observer.Observe('le', SummaryPk(R));
        R.SetFilter(Dc, '>=%1', 0.00012345678901234567999);
        Observer.Observe('ge', SummaryPk(R));
        R.SetFilter(Dc, '<>%1', 0.00012345678901234567999);
        Observer.Observe('ne', SummaryPk(R));
        Observer.Expect('range', '1|next|next|No');
        Observer.Expect('eq', '1|next|next|No');
        Observer.Expect('lt', '3|lo|target|No');
        Observer.Expect('gt', '1|one|one|No');
        Observer.Expect('le', '4|lo|next|No');
        Observer.Expect('ge', '2|next|one|No');
        Observer.Expect('ne', '4|lo|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Pk_Over20CutsToTiny()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        R.SetRange(Dc, 0.000000000000000000019);
        Observer.Observe('range', SummaryPk(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.000000000000000000019);
        Observer.Observe('eq', SummaryPk(R));
        R.SetFilter(Dc, '<%1', 0.000000000000000000019);
        Observer.Observe('lt', SummaryPk(R));
        R.SetFilter(Dc, '>%1', 0.000000000000000000019);
        Observer.Observe('gt', SummaryPk(R));
        R.SetFilter(Dc, '<=%1', 0.000000000000000000019);
        Observer.Observe('le', SummaryPk(R));
        R.SetFilter(Dc, '>=%1', 0.000000000000000000019);
        Observer.Observe('ge', SummaryPk(R));
        R.SetFilter(Dc, '<>%1', 0.000000000000000000019);
        Observer.Observe('ne', SummaryPk(R));
        Observer.Expect('range', '1|-|-|No');
        Observer.Expect('eq', '1|-|-|No');
        Observer.Expect('lt', '1|lo|lo|No');
        Observer.Expect('gt', '3|target|one|No');
        Observer.Expect('le', '2|lo|tiny|No');
        Observer.Expect('ge', '4|tiny|one|No');
        Observer.Expect('ne', '4|lo|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Pk_Over20CutsToZero()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        R.SetRange(Dc, 0.0000000000000000000099);
        Observer.Observe('range', SummaryPk(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.0000000000000000000099);
        Observer.Observe('eq', SummaryPk(R));
        R.SetFilter(Dc, '<%1', 0.0000000000000000000099);
        Observer.Observe('lt', SummaryPk(R));
        R.SetFilter(Dc, '>%1', 0.0000000000000000000099);
        Observer.Observe('gt', SummaryPk(R));
        R.SetFilter(Dc, '<=%1', 0.0000000000000000000099);
        Observer.Observe('le', SummaryPk(R));
        R.SetFilter(Dc, '>=%1', 0.0000000000000000000099);
        Observer.Observe('ge', SummaryPk(R));
        R.SetFilter(Dc, '<>%1', 0.0000000000000000000099);
        Observer.Observe('ne', SummaryPk(R));
        Observer.Expect('range', '1|-|-|No');
        Observer.Expect('eq', '1|-|-|No');
        Observer.Expect('lt', '0|-|-|Yes');
        Observer.Expect('gt', '4|tiny|one|No');
        Observer.Expect('le', '1|lo|lo|No');
        Observer.Expect('ge', '5|lo|one|No');
        Observer.Expect('ne', '4|tiny|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure FilterRange_Pk_Over20()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        R.SetRange(Dc, 0, 0.00012345678901234567891);
        Observer.Observe('zero_to_over20', SummaryPk(R));
        R.SetRange(Dc, 0.00012345678901234567891, 1);
        Observer.Observe('over20_to_one', SummaryPk(R));
        R.SetRange(Dc, 0.00012345678901234567891, 0.00012345678901234567999);
        Observer.Observe('over20_to_over20_otherTail', SummaryPk(R));
        R.SetRange(Dc, 0.00012345678901234567891, 0.00012345678901234568);
        Observer.Observe('over20_to_next', SummaryPk(R));
        R.SetFilter(Dc, '%1|%2', 0.00012345678901234567891, 1);
        Observer.Observe('over20_or_one', SummaryPk(R));
        R.SetFilter(Dc, '%1..%2', 0.00012345678901234567891, 0.00012345678901234568);
        Observer.Observe('over20_dotdot_next', SummaryPk(R));
        Observer.Expect('zero_to_over20', '3|lo|target|No');
        Observer.Expect('over20_to_one', '3|target|one|No');
        Observer.Expect('over20_to_over20_otherTail', '2|target|next|No');
        Observer.Expect('over20_to_next', '2|target|next|No');
        Observer.Expect('over20_or_one', '2|target|one|No');
        Observer.Expect('over20_dotdot_next', '2|target|next|No');
        Observer.Verify();
    end;

    [Test]
    procedure FilterDeleteAll_Pk_Over20()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        R.SetRange(Dc, 0.00012345678901234567891);
        R.DeleteAll();
        R.Reset();
        Observer.Observe('left', InfosPk());
        Observer.Expect('left', 'lo,tiny,next,one,');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Comp_Over20()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        SeedComp();
        R.SetRange(Dc, 0.00012345678901234567891);
        Observer.Observe('range', SummaryComp(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.00012345678901234567891);
        Observer.Observe('eq', SummaryComp(R));
        R.SetFilter(Dc, '<%1', 0.00012345678901234567891);
        Observer.Observe('lt', SummaryComp(R));
        R.SetFilter(Dc, '>%1', 0.00012345678901234567891);
        Observer.Observe('gt', SummaryComp(R));
        R.SetFilter(Dc, '<=%1', 0.00012345678901234567891);
        Observer.Observe('le', SummaryComp(R));
        R.SetFilter(Dc, '>=%1', 0.00012345678901234567891);
        Observer.Observe('ge', SummaryComp(R));
        R.SetFilter(Dc, '<>%1', 0.00012345678901234567891);
        Observer.Observe('ne', SummaryComp(R));
        Observer.Expect('range', '1|target|target|No');
        Observer.Expect('eq', '1|target|target|No');
        Observer.Expect('lt', '2|lo|tiny|No');
        Observer.Expect('gt', '2|next|one|No');
        Observer.Expect('le', '3|lo|target|No');
        Observer.Expect('ge', '3|target|one|No');
        Observer.Expect('ne', '4|lo|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Comp_Exact20()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        SeedComp();
        R.SetRange(Dc, 0.00012345678901234567);
        Observer.Observe('range', SummaryComp(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.00012345678901234567);
        Observer.Observe('eq', SummaryComp(R));
        R.SetFilter(Dc, '<%1', 0.00012345678901234567);
        Observer.Observe('lt', SummaryComp(R));
        R.SetFilter(Dc, '>%1', 0.00012345678901234567);
        Observer.Observe('gt', SummaryComp(R));
        R.SetFilter(Dc, '<=%1', 0.00012345678901234567);
        Observer.Observe('le', SummaryComp(R));
        R.SetFilter(Dc, '>=%1', 0.00012345678901234567);
        Observer.Observe('ge', SummaryComp(R));
        R.SetFilter(Dc, '<>%1', 0.00012345678901234567);
        Observer.Observe('ne', SummaryComp(R));
        Observer.Expect('range', '1|target|target|No');
        Observer.Expect('eq', '1|target|target|No');
        Observer.Expect('lt', '2|lo|tiny|No');
        Observer.Expect('gt', '2|next|one|No');
        Observer.Expect('le', '3|lo|target|No');
        Observer.Expect('ge', '3|target|one|No');
        Observer.Expect('ne', '4|lo|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Comp_Over20OtherTail()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        SeedComp();
        R.SetRange(Dc, 0.00012345678901234567999);
        Observer.Observe('range', SummaryComp(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.00012345678901234567999);
        Observer.Observe('eq', SummaryComp(R));
        R.SetFilter(Dc, '<%1', 0.00012345678901234567999);
        Observer.Observe('lt', SummaryComp(R));
        R.SetFilter(Dc, '>%1', 0.00012345678901234567999);
        Observer.Observe('gt', SummaryComp(R));
        R.SetFilter(Dc, '<=%1', 0.00012345678901234567999);
        Observer.Observe('le', SummaryComp(R));
        R.SetFilter(Dc, '>=%1', 0.00012345678901234567999);
        Observer.Observe('ge', SummaryComp(R));
        R.SetFilter(Dc, '<>%1', 0.00012345678901234567999);
        Observer.Observe('ne', SummaryComp(R));
        Observer.Expect('range', '1|next|next|No');
        Observer.Expect('eq', '1|next|next|No');
        Observer.Expect('lt', '3|lo|target|No');
        Observer.Expect('gt', '1|one|one|No');
        Observer.Expect('le', '4|lo|next|No');
        Observer.Expect('ge', '2|next|one|No');
        Observer.Expect('ne', '4|lo|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Comp_Over20CutsToTiny()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        SeedComp();
        R.SetRange(Dc, 0.000000000000000000019);
        Observer.Observe('range', SummaryComp(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.000000000000000000019);
        Observer.Observe('eq', SummaryComp(R));
        R.SetFilter(Dc, '<%1', 0.000000000000000000019);
        Observer.Observe('lt', SummaryComp(R));
        R.SetFilter(Dc, '>%1', 0.000000000000000000019);
        Observer.Observe('gt', SummaryComp(R));
        R.SetFilter(Dc, '<=%1', 0.000000000000000000019);
        Observer.Observe('le', SummaryComp(R));
        R.SetFilter(Dc, '>=%1', 0.000000000000000000019);
        Observer.Observe('ge', SummaryComp(R));
        R.SetFilter(Dc, '<>%1', 0.000000000000000000019);
        Observer.Observe('ne', SummaryComp(R));
        Observer.Expect('range', '1|tiny|tiny|No');
        Observer.Expect('eq', '1|tiny|tiny|No');
        Observer.Expect('lt', '1|lo|lo|No');
        Observer.Expect('gt', '3|target|one|No');
        Observer.Expect('le', '2|lo|tiny|No');
        Observer.Expect('ge', '4|tiny|one|No');
        Observer.Expect('ne', '4|lo|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Comp_Over20CutsToZero()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        SeedComp();
        R.SetRange(Dc, 0.0000000000000000000099);
        Observer.Observe('range', SummaryComp(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.0000000000000000000099);
        Observer.Observe('eq', SummaryComp(R));
        R.SetFilter(Dc, '<%1', 0.0000000000000000000099);
        Observer.Observe('lt', SummaryComp(R));
        R.SetFilter(Dc, '>%1', 0.0000000000000000000099);
        Observer.Observe('gt', SummaryComp(R));
        R.SetFilter(Dc, '<=%1', 0.0000000000000000000099);
        Observer.Observe('le', SummaryComp(R));
        R.SetFilter(Dc, '>=%1', 0.0000000000000000000099);
        Observer.Observe('ge', SummaryComp(R));
        R.SetFilter(Dc, '<>%1', 0.0000000000000000000099);
        Observer.Observe('ne', SummaryComp(R));
        Observer.Expect('range', '1|lo|lo|No');
        Observer.Expect('eq', '1|lo|lo|No');
        Observer.Expect('lt', '0|-|-|Yes');
        Observer.Expect('gt', '4|tiny|one|No');
        Observer.Expect('le', '1|lo|lo|No');
        Observer.Expect('ge', '5|lo|one|No');
        Observer.Expect('ne', '4|tiny|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure FilterRange_Comp_Over20()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        SeedComp();
        R.SetRange(Dc, 0, 0.00012345678901234567891);
        Observer.Observe('zero_to_over20', SummaryComp(R));
        R.SetRange(Dc, 0.00012345678901234567891, 1);
        Observer.Observe('over20_to_one', SummaryComp(R));
        R.SetRange(Dc, 0.00012345678901234567891, 0.00012345678901234567999);
        Observer.Observe('over20_to_over20_otherTail', SummaryComp(R));
        R.SetRange(Dc, 0.00012345678901234567891, 0.00012345678901234568);
        Observer.Observe('over20_to_next', SummaryComp(R));
        R.SetFilter(Dc, '%1|%2', 0.00012345678901234567891, 1);
        Observer.Observe('over20_or_one', SummaryComp(R));
        R.SetFilter(Dc, '%1..%2', 0.00012345678901234567891, 0.00012345678901234568);
        Observer.Observe('over20_dotdot_next', SummaryComp(R));
        Observer.Expect('zero_to_over20', '3|lo|target|No');
        Observer.Expect('over20_to_one', '3|target|one|No');
        Observer.Expect('over20_to_over20_otherTail', '2|target|next|No');
        Observer.Expect('over20_to_next', '2|target|next|No');
        Observer.Expect('over20_or_one', '2|target|one|No');
        Observer.Expect('over20_dotdot_next', '2|target|next|No');
        Observer.Verify();
    end;

    [Test]
    procedure FilterDeleteAll_Comp_Over20()
    var
        R: Record "REC DecKeyOps Comp";
    begin
        SeedComp();
        R.SetRange(Dc, 0.00012345678901234567891);
        R.DeleteAll();
        R.Reset();
        Observer.Observe('left', InfosComp());
        Observer.Expect('left', 'lo,tiny,next,one,');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Uq_Over20()
    var
        R: Record "REC DecKeyOps Uq";
    begin
        SeedUq();
        R.SetRange(Dc, 0.00012345678901234567891);
        Observer.Observe('range', SummaryUq(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.00012345678901234567891);
        Observer.Observe('eq', SummaryUq(R));
        R.SetFilter(Dc, '<%1', 0.00012345678901234567891);
        Observer.Observe('lt', SummaryUq(R));
        R.SetFilter(Dc, '>%1', 0.00012345678901234567891);
        Observer.Observe('gt', SummaryUq(R));
        R.SetFilter(Dc, '<=%1', 0.00012345678901234567891);
        Observer.Observe('le', SummaryUq(R));
        R.SetFilter(Dc, '>=%1', 0.00012345678901234567891);
        Observer.Observe('ge', SummaryUq(R));
        R.SetFilter(Dc, '<>%1', 0.00012345678901234567891);
        Observer.Observe('ne', SummaryUq(R));
        Observer.Expect('range', '1|target|target|No');
        Observer.Expect('eq', '1|target|target|No');
        Observer.Expect('lt', '2|lo|tiny|No');
        Observer.Expect('gt', '2|next|one|No');
        Observer.Expect('le', '3|lo|target|No');
        Observer.Expect('ge', '3|target|one|No');
        Observer.Expect('ne', '4|lo|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Uq_Exact20()
    var
        R: Record "REC DecKeyOps Uq";
    begin
        SeedUq();
        R.SetRange(Dc, 0.00012345678901234567);
        Observer.Observe('range', SummaryUq(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.00012345678901234567);
        Observer.Observe('eq', SummaryUq(R));
        R.SetFilter(Dc, '<%1', 0.00012345678901234567);
        Observer.Observe('lt', SummaryUq(R));
        R.SetFilter(Dc, '>%1', 0.00012345678901234567);
        Observer.Observe('gt', SummaryUq(R));
        R.SetFilter(Dc, '<=%1', 0.00012345678901234567);
        Observer.Observe('le', SummaryUq(R));
        R.SetFilter(Dc, '>=%1', 0.00012345678901234567);
        Observer.Observe('ge', SummaryUq(R));
        R.SetFilter(Dc, '<>%1', 0.00012345678901234567);
        Observer.Observe('ne', SummaryUq(R));
        Observer.Expect('range', '1|target|target|No');
        Observer.Expect('eq', '1|target|target|No');
        Observer.Expect('lt', '2|lo|tiny|No');
        Observer.Expect('gt', '2|next|one|No');
        Observer.Expect('le', '3|lo|target|No');
        Observer.Expect('ge', '3|target|one|No');
        Observer.Expect('ne', '4|lo|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Uq_Over20OtherTail()
    var
        R: Record "REC DecKeyOps Uq";
    begin
        SeedUq();
        R.SetRange(Dc, 0.00012345678901234567999);
        Observer.Observe('range', SummaryUq(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.00012345678901234567999);
        Observer.Observe('eq', SummaryUq(R));
        R.SetFilter(Dc, '<%1', 0.00012345678901234567999);
        Observer.Observe('lt', SummaryUq(R));
        R.SetFilter(Dc, '>%1', 0.00012345678901234567999);
        Observer.Observe('gt', SummaryUq(R));
        R.SetFilter(Dc, '<=%1', 0.00012345678901234567999);
        Observer.Observe('le', SummaryUq(R));
        R.SetFilter(Dc, '>=%1', 0.00012345678901234567999);
        Observer.Observe('ge', SummaryUq(R));
        R.SetFilter(Dc, '<>%1', 0.00012345678901234567999);
        Observer.Observe('ne', SummaryUq(R));
        Observer.Expect('range', '1|next|next|No');
        Observer.Expect('eq', '1|next|next|No');
        Observer.Expect('lt', '3|lo|target|No');
        Observer.Expect('gt', '1|one|one|No');
        Observer.Expect('le', '4|lo|next|No');
        Observer.Expect('ge', '2|next|one|No');
        Observer.Expect('ne', '4|lo|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Uq_Over20CutsToTiny()
    var
        R: Record "REC DecKeyOps Uq";
    begin
        SeedUq();
        R.SetRange(Dc, 0.000000000000000000019);
        Observer.Observe('range', SummaryUq(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.000000000000000000019);
        Observer.Observe('eq', SummaryUq(R));
        R.SetFilter(Dc, '<%1', 0.000000000000000000019);
        Observer.Observe('lt', SummaryUq(R));
        R.SetFilter(Dc, '>%1', 0.000000000000000000019);
        Observer.Observe('gt', SummaryUq(R));
        R.SetFilter(Dc, '<=%1', 0.000000000000000000019);
        Observer.Observe('le', SummaryUq(R));
        R.SetFilter(Dc, '>=%1', 0.000000000000000000019);
        Observer.Observe('ge', SummaryUq(R));
        R.SetFilter(Dc, '<>%1', 0.000000000000000000019);
        Observer.Observe('ne', SummaryUq(R));
        Observer.Expect('range', '1|tiny|tiny|No');
        Observer.Expect('eq', '1|tiny|tiny|No');
        Observer.Expect('lt', '1|lo|lo|No');
        Observer.Expect('gt', '3|target|one|No');
        Observer.Expect('le', '2|lo|tiny|No');
        Observer.Expect('ge', '4|tiny|one|No');
        Observer.Expect('ne', '4|lo|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Uq_Over20CutsToZero()
    var
        R: Record "REC DecKeyOps Uq";
    begin
        SeedUq();
        R.SetRange(Dc, 0.0000000000000000000099);
        Observer.Observe('range', SummaryUq(R));
        R.Reset();
        R.SetFilter(Dc, '%1', 0.0000000000000000000099);
        Observer.Observe('eq', SummaryUq(R));
        R.SetFilter(Dc, '<%1', 0.0000000000000000000099);
        Observer.Observe('lt', SummaryUq(R));
        R.SetFilter(Dc, '>%1', 0.0000000000000000000099);
        Observer.Observe('gt', SummaryUq(R));
        R.SetFilter(Dc, '<=%1', 0.0000000000000000000099);
        Observer.Observe('le', SummaryUq(R));
        R.SetFilter(Dc, '>=%1', 0.0000000000000000000099);
        Observer.Observe('ge', SummaryUq(R));
        R.SetFilter(Dc, '<>%1', 0.0000000000000000000099);
        Observer.Observe('ne', SummaryUq(R));
        Observer.Expect('range', '1|lo|lo|No');
        Observer.Expect('eq', '1|lo|lo|No');
        Observer.Expect('lt', '0|-|-|Yes');
        Observer.Expect('gt', '4|tiny|one|No');
        Observer.Expect('le', '1|lo|lo|No');
        Observer.Expect('ge', '5|lo|one|No');
        Observer.Expect('ne', '4|tiny|one|No');
        Observer.Verify();
    end;

    [Test]
    procedure FilterRange_Uq_Over20()
    var
        R: Record "REC DecKeyOps Uq";
    begin
        SeedUq();
        R.SetRange(Dc, 0, 0.00012345678901234567891);
        Observer.Observe('zero_to_over20', SummaryUq(R));
        R.SetRange(Dc, 0.00012345678901234567891, 1);
        Observer.Observe('over20_to_one', SummaryUq(R));
        R.SetRange(Dc, 0.00012345678901234567891, 0.00012345678901234567999);
        Observer.Observe('over20_to_over20_otherTail', SummaryUq(R));
        R.SetRange(Dc, 0.00012345678901234567891, 0.00012345678901234568);
        Observer.Observe('over20_to_next', SummaryUq(R));
        R.SetFilter(Dc, '%1|%2', 0.00012345678901234567891, 1);
        Observer.Observe('over20_or_one', SummaryUq(R));
        R.SetFilter(Dc, '%1..%2', 0.00012345678901234567891, 0.00012345678901234568);
        Observer.Observe('over20_dotdot_next', SummaryUq(R));
        Observer.Expect('zero_to_over20', '3|lo|target|No');
        Observer.Expect('over20_to_one', '3|target|one|No');
        Observer.Expect('over20_to_over20_otherTail', '2|target|next|No');
        Observer.Expect('over20_to_next', '2|target|next|No');
        Observer.Expect('over20_or_one', '2|target|one|No');
        Observer.Expect('over20_dotdot_next', '2|target|next|No');
        Observer.Verify();
    end;

    [Test]
    procedure FilterDeleteAll_Uq_Over20()
    var
        R: Record "REC DecKeyOps Uq";
    begin
        SeedUq();
        R.SetRange(Dc, 0.00012345678901234567891);
        R.DeleteAll();
        R.Reset();
        Observer.Observe('left', InfosUq());
        Observer.Expect('left', 'lo,tiny,next,one,');
        Observer.Verify();
    end;

    [Test]
    procedure FilterReads_Pk_Over20()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        R.SetRange(Dc, 0.00012345678901234567891);
        Observer.Observe('count', Format(R.Count()));
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Observer.Observe('findfirst', ReadPk(R, 'F'));
        Observer.Observe('findlast', ReadPk(R, 'L'));
        Observer.Observe('findset', ReadPk(R, 'S'));
        Observer.Observe('find_minus', ReadPk(R, '-'));
        Observer.Observe('find_plus', ReadPk(R, '+'));
        Observer.Observe('find_eq', ReadPk(R, '='));
        R.SetRange(Info, 'target');
        Observer.Observe('info_count', Format(R.Count()));
        Observer.Observe('info_findfirst', ReadPk(R, 'F'));
        Observer.Observe('info_find_eq', ReadPk(R, '='));
        Observer.Expect('count', '1');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', 'No|untouched');
        Observer.Expect('findlast', 'No|untouched');
        Observer.Expect('findset', 'No|untouched');
        Observer.Expect('find_minus', 'No|untouched');
        Observer.Expect('find_plus', 'No|untouched');
        Observer.Expect('find_eq', 'No|untouched');
        Observer.Expect('info_count', '1');
        Observer.Expect('info_findfirst', 'No|untouched');
        Observer.Expect('info_find_eq', 'No|untouched');
        Observer.Verify();
    end;

    [Test]
    procedure FilterReads_Pk_Exact20()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        R.SetRange(Dc, 0.00012345678901234567);
        Observer.Observe('count', Format(R.Count()));
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Observer.Observe('findfirst', ReadPk(R, 'F'));
        Observer.Observe('findlast', ReadPk(R, 'L'));
        Observer.Observe('findset', ReadPk(R, 'S'));
        Observer.Observe('find_minus', ReadPk(R, '-'));
        Observer.Observe('find_plus', ReadPk(R, '+'));
        Observer.Observe('find_eq', ReadPk(R, '='));
        R.SetRange(Info, 'target');
        Observer.Observe('info_count', Format(R.Count()));
        Observer.Observe('info_findfirst', ReadPk(R, 'F'));
        Observer.Observe('info_find_eq', ReadPk(R, '='));
        Observer.Expect('count', '1');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', 'Yes|target');
        Observer.Expect('findlast', 'Yes|target');
        Observer.Expect('findset', 'Yes|target');
        Observer.Expect('find_minus', 'Yes|target');
        Observer.Expect('find_plus', 'Yes|target');
        Observer.Expect('find_eq', 'Yes|target');
        Observer.Expect('info_count', '1');
        Observer.Expect('info_findfirst', 'Yes|target');
        Observer.Expect('info_find_eq', 'Yes|target');
        Observer.Verify();
    end;

    [Test]
    procedure FilterReads_Pk_Over20OtherTail()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        R.SetRange(Dc, 0.00012345678901234567999);
        Observer.Observe('count', Format(R.Count()));
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Observer.Observe('findfirst', ReadPk(R, 'F'));
        Observer.Observe('findlast', ReadPk(R, 'L'));
        Observer.Observe('findset', ReadPk(R, 'S'));
        Observer.Observe('find_minus', ReadPk(R, '-'));
        Observer.Observe('find_plus', ReadPk(R, '+'));
        Observer.Observe('find_eq', ReadPk(R, '='));
        R.SetRange(Info, 'target');
        Observer.Observe('info_count', Format(R.Count()));
        Observer.Observe('info_findfirst', ReadPk(R, 'F'));
        Observer.Observe('info_find_eq', ReadPk(R, '='));
        Observer.Expect('count', '1');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', 'Yes|next');
        Observer.Expect('findlast', 'Yes|next');
        Observer.Expect('findset', 'Yes|next');
        Observer.Expect('find_minus', 'Yes|next');
        Observer.Expect('find_plus', 'Yes|next');
        Observer.Expect('find_eq', 'Yes|next');
        Observer.Expect('info_count', '0');
        Observer.Expect('info_findfirst', 'No|untouched');
        Observer.Expect('info_find_eq', 'No|untouched');
        Observer.Verify();
    end;

    [Test]
    procedure FilterReads_Pk_Over20CutsToTiny()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        R.SetRange(Dc, 0.000000000000000000019);
        Observer.Observe('count', Format(R.Count()));
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Observer.Observe('findfirst', ReadPk(R, 'F'));
        Observer.Observe('findlast', ReadPk(R, 'L'));
        Observer.Observe('findset', ReadPk(R, 'S'));
        Observer.Observe('find_minus', ReadPk(R, '-'));
        Observer.Observe('find_plus', ReadPk(R, '+'));
        Observer.Observe('find_eq', ReadPk(R, '='));
        R.SetRange(Info, 'target');
        Observer.Observe('info_count', Format(R.Count()));
        Observer.Observe('info_findfirst', ReadPk(R, 'F'));
        Observer.Observe('info_find_eq', ReadPk(R, '='));
        Observer.Expect('count', '1');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', 'No|untouched');
        Observer.Expect('findlast', 'No|untouched');
        Observer.Expect('findset', 'No|untouched');
        Observer.Expect('find_minus', 'No|untouched');
        Observer.Expect('find_plus', 'No|untouched');
        Observer.Expect('find_eq', 'No|untouched');
        Observer.Expect('info_count', '0');
        Observer.Expect('info_findfirst', 'No|untouched');
        Observer.Expect('info_find_eq', 'No|untouched');
        Observer.Verify();
    end;

    [Test]
    procedure FilterReads_Pk_Over20CutsToZero()
    var
        R: Record "REC DecKeyOps Pk";
    begin
        SeedPk();
        R.SetRange(Dc, 0.0000000000000000000099);
        Observer.Observe('count', Format(R.Count()));
        Observer.Observe('isempty', Format(R.IsEmpty()));
        Observer.Observe('findfirst', ReadPk(R, 'F'));
        Observer.Observe('findlast', ReadPk(R, 'L'));
        Observer.Observe('findset', ReadPk(R, 'S'));
        Observer.Observe('find_minus', ReadPk(R, '-'));
        Observer.Observe('find_plus', ReadPk(R, '+'));
        Observer.Observe('find_eq', ReadPk(R, '='));
        R.SetRange(Info, 'target');
        Observer.Observe('info_count', Format(R.Count()));
        Observer.Observe('info_findfirst', ReadPk(R, 'F'));
        Observer.Observe('info_find_eq', ReadPk(R, '='));
        Observer.Expect('count', '1');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst', 'No|untouched');
        Observer.Expect('findlast', 'No|untouched');
        Observer.Expect('findset', 'No|untouched');
        Observer.Expect('find_minus', 'No|untouched');
        Observer.Expect('find_plus', 'No|untouched');
        Observer.Expect('find_eq', 'No|untouched');
        Observer.Expect('info_count', '0');
        Observer.Expect('info_findfirst', 'No|untouched');
        Observer.Expect('info_find_eq', 'No|untouched');
        Observer.Verify();
    end;

    local procedure ReadPk(var R: Record "REC DecKeyOps Pk"; Mode: Text): Text
    var
        Found: Boolean;
    begin
        R.Info := 'untouched';
        case Mode of
            'F':
                Found := R.FindFirst();
            'L':
                Found := R.FindLast();
            'S':
                Found := R.FindSet();
            else
                Found := R.Find(Mode);
        end;
        exit(Format(Found) + '|' + R.Info);
    end;

}
