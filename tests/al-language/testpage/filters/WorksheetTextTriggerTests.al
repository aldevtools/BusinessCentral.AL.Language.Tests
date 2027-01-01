// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// On a trapped Worksheet page: what a =0 text on a Boolean field runs, and what the page shows after it, when the
// page has triggers, extensions, an event subscriber or a FactBox. S = stored source, T = temporary source.
// Rows = six rows, Empty = no row. The observed text:
//   pre=<row>[ box=<row>]:<log>   the row and the log before the text
//   set=<log>                     the log of SetFilter
//   g=                            TestPage GetFilter(Flag)
//   id=<row>[ box=<row>]:<log>    the row after the text
//   tr= lines= added=             trace rows, stored line rows, stored line ids above 100

codeunit 89967 "XA R5T Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "XA R5T Log";

    local procedure Seed(E: Boolean)
    var
        Line: Record "XA R5T Line";
        Line2: Record "XA R5T Line2";
        Tr: Record "XA R5T Trace";
        Prep: Codeunit "XA R5T Prep";
        I: Integer;
    begin
        Tr.DeleteAll();
        Prep.Fill(Line);
        Line2.DeleteAll();
        for I := 1 to 6 do begin
            Line2.Id := I;
            Line2.Flag := I mod 3 = 1;
            Line2.Insert();
        end;
        if E then begin
            Line.DeleteAll();
            Line2.DeleteAll();
        end;
        Log.Take();
    end;

    local procedure Counts(): Text
    var
        Line: Record "XA R5T Line";
        Tr: Record "XA R5T Trace";
        Ids: Text;
    begin
        if Line.FindSet() then
            repeat
                if Line.Id > 100 then
                    Ids += Format(Line.Id) + ',';
            until Line.Next() = 0;
        exit('tr=' + Format(Tr.Count()) + ' lines=' + Format(Line.Count()) + ' added=' + Ids);
    end;

    local procedure SNewIns(E: Boolean) R: Text
    var
        P: TestPage "XA R5T S NewIns";
        H: Page "XA R5T S NewIns";
    begin
        Seed(E);
        P.Trap();
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ':' + Log.Take() + ' ' + Counts();
    end;

    local procedure SNewNo(E: Boolean) R: Text
    var
        P: TestPage "XA R5T S NewNo";
        H: Page "XA R5T S NewNo";
    begin
        Seed(E);
        P.Trap();
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ':' + Log.Take() + ' ' + Counts();
    end;

    local procedure TNewIns(E: Boolean) R: Text
    var
        P: TestPage "XA R5T T NewIns";
        H: Page "XA R5T T NewIns";
    begin
        Seed(E);
        H.Fill(E);
        Log.Take();
        P.Trap();
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ':' + Log.Take() + ' ' + Counts();
    end;

    local procedure TNewNo(E: Boolean) R: Text
    var
        P: TestPage "XA R5T T NewNo";
        H: Page "XA R5T T NewNo";
    begin
        Seed(E);
        H.Fill(E);
        Log.Take();
        P.Trap();
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ':' + Log.Take() + ' ' + Counts();
    end;

    local procedure SSub(E: Boolean) R: Text
    var
        P: TestPage "XA R5T S Sub";
        H: Page "XA R5T S Sub";
    begin
        Seed(E);
        P.Trap();
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ':' + Log.Take() + ' ' + Counts();
    end;

    local procedure SSubIns(E: Boolean) R: Text
    var
        P: TestPage "XA R5T S SubIns";
        H: Page "XA R5T S SubIns";
    begin
        Seed(E);
        P.Trap();
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ':' + Log.Take() + ' ' + Counts();
    end;

    local procedure SOpen(E: Boolean) R: Text
    var
        P: TestPage "XA R5T S Open";
        H: Page "XA R5T S Open";
    begin
        Seed(E);
        P.Trap();
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ':' + Log.Take() + ' ' + Counts();
    end;

    local procedure SExtOpen(E: Boolean) R: Text
    var
        P: TestPage "XA R5T S ExtOpen";
        H: Page "XA R5T S ExtOpen";
    begin
        Seed(E);
        P.Trap();
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ':' + Log.Take() + ' ' + Counts();
    end;

    local procedure STabExt(E: Boolean) R: Text
    var
        P: TestPage "XA R5T S TabExt";
        H: Page "XA R5T S TabExt";
        Line2: Record "XA R5T Line2";
    begin
        Seed(E);
        P.Trap();
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ':' + Log.Take() + ' lines2=' + Format(Line2.Count());
    end;

    local procedure SFbIns(E: Boolean) R: Text
    var
        P: TestPage "XA R5T S FbIns";
        H: Page "XA R5T S FbIns";
    begin
        Seed(E);
        P.Trap();
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ' box=' + P.Box.BoxId.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ' box=' + P.Box.BoxId.Value() + ':' + Log.Take() + ' ' + Counts();
    end;

    local procedure SHidden(E: Boolean) R: Text
    var
        P: TestPage "XA R5T S Hidden";
        H: Page "XA R5T S Hidden";
    begin
        Seed(E);
        P.Trap();
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ':' + Log.Take() + ' ' + Counts();
    end;

    [Test]
    procedure S_NewIns_Rows()
    begin
        Assert.AreEqual('pre=1: set= g= id=1: tr=0 lines=6 added=', SNewIns(false), 'S_NewIns_Rows');
    end;

    [Test]
    procedure S_NewIns_Empty()
    begin
        Assert.AreEqual('pre=900:new n=0;new n=1; set= g= id=501: tr=2 lines=2 added=501,502,', SNewIns(true), 'S_NewIns_Empty');
    end;

    [Test]
    procedure S_NewNo_Rows()
    begin
        Assert.AreEqual('pre=1: set= g= id=1: tr=0 lines=6 added=', SNewNo(false), 'S_NewNo_Rows');
    end;

    [Test]
    procedure S_NewNo_Empty()
    begin
        Assert.AreEqual('pre=:new n=0; set= g= id=501: tr=1 lines=1 added=501,', SNewNo(true), 'S_NewNo_Empty');
    end;

    [Test]
    procedure T_NewIns_Rows()
    begin
        Assert.AreEqual('pre=6: set= g= id=1: tr=0 lines=6 added=', TNewIns(false), 'T_NewIns_Rows');
    end;

    [Test]
    procedure T_NewIns_Empty()
    begin
        Assert.AreEqual('pre=900:new n=0;new n=1; set= g= id=700: tr=2 lines=2 added=501,502,', TNewIns(true), 'T_NewIns_Empty');
    end;

    [Test]
    procedure T_NewNo_Rows()
    begin
        Assert.AreEqual('pre=6: set= g= id=1: tr=0 lines=6 added=', TNewNo(false), 'T_NewNo_Rows');
    end;

    [Test]
    procedure T_NewNo_Empty()
    begin
        Assert.AreEqual('pre=:new n=0; set= g= id=700: tr=1 lines=1 added=501,', TNewNo(true), 'T_NewNo_Empty');
    end;

    [Test]
    procedure S_Sub_Rows()
    begin
        Assert.AreEqual('pre=1: set= g= id=1: tr=0 lines=6 added=', SSub(false), 'S_Sub_Rows');
    end;

    [Test]
    procedure S_Sub_Empty()
    begin
        Assert.AreEqual('pre=:new n=-1; set= g= id=501: tr=1 lines=1 added=501,', SSub(true), 'S_Sub_Empty');
    end;

    [Test]
    procedure S_SubIns_Rows()
    begin
        Assert.AreEqual('pre=1: set= g= id=1: tr=0 lines=6 added=', SSubIns(false), 'S_SubIns_Rows');
    end;

    [Test]
    procedure S_SubIns_Empty()
    begin
        Assert.AreEqual('pre=0:new n=-1;new n=-1; set= g= id=501: tr=2 lines=2 added=501,502,', SSubIns(true), 'S_SubIns_Empty');
    end;

    [Test]
    procedure S_OnOpenPage_Rows()
    begin
        Assert.AreEqual('pre=1:open; set= g= id=1: tr=0 lines=6 added=', SOpen(false), 'S_OnOpenPage_Rows');
    end;

    [Test]
    procedure S_OnOpenPage_Empty()
    begin
        Assert.AreEqual('pre=:open; set= g= id=: tr=0 lines=0 added=', SOpen(true), 'S_OnOpenPage_Empty');
    end;

    [Test]
    procedure S_ExtOnOpenPage_Rows()
    begin
        Assert.AreEqual('pre=1:xopen; set= g= id=1: tr=0 lines=6 added=', SExtOpen(false), 'S_ExtOnOpenPage_Rows');
    end;

    [Test]
    procedure S_ExtOnOpenPage_Empty()
    begin
        Assert.AreEqual('pre=:xopen; set= g= id=: tr=0 lines=0 added=', SExtOpen(true), 'S_ExtOnOpenPage_Empty');
    end;

    [Test]
    procedure S_TableExt_Rows()
    begin
        Assert.AreEqual('pre=1: set= g= id=1: lines2=6', STabExt(false), 'S_TableExt_Rows');
    end;

    [Test]
    procedure S_TableExt_Empty()
    begin
        Assert.AreEqual('pre=: set= g= id=: lines2=0', STabExt(true), 'S_TableExt_Empty');
    end;

    [Test]
    procedure S_FactBoxInsert_Rows()
    begin
        Assert.AreEqual('pre=1 box=1:box1; set= g= id=1 box=1: tr=0 lines=6 added=', SFbIns(false), 'S_FactBoxInsert_Rows');
    end;

    [Test]
    procedure S_FactBoxInsert_Empty()
    begin
        Assert.AreEqual('pre=0 box=: set= g= id=0 box=: tr=0 lines=0 added=', SFbIns(true), 'S_FactBoxInsert_Empty');
    end;

    [Test]
    procedure S_HiddenField_Rows()
    begin
        Assert.AreEqual('pre=1: set= g= id=1: tr=0 lines=6 added=', SHidden(false), 'S_HiddenField_Rows');
    end;

    [Test]
    procedure S_HiddenField_Empty()
    begin
        Assert.AreEqual('pre=: set= g= id=: tr=0 lines=0 added=', SHidden(true), 'S_HiddenField_Empty');
    end;
}
