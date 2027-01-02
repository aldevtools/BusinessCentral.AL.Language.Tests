// Which items of a MediaSet a record sees, by the company of the record: MediaSet.ImportStream stores the items in
// the company of the record it goes through, and a record of another company that holds the set id does not see them.
// The tests need a second company.
table 50624 "LT MRC Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Pics; MediaSet) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 50625 "LT MRC Blob"
{
    TableType = Temporary;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Data; Blob) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 50626 "LT MRC Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure GetThenChange()
    var
        Rec: Record "LT MRC Row";
        R: Text;
    begin
        Own(Rec, 1, 2);
        R := Format(Rec.Pics.Count());
        Rec.ChangeCompany(OtherCompany());
        Assert.AreEqual('2 0', R + ' ' + Format(Rec.Pics.Count()), 'own, then the record changes company');
    end;

    [Test]
    procedure GetOtherThenBack()
    var
        Rec: Record "LT MRC Row";
        R: Text;
    begin
        Other(Rec, 1, 2);
        R := Format(Rec.Pics.Count());
        Rec.ChangeCompany();
        Assert.AreEqual('2 0', R + ' ' + Format(Rec.Pics.Count()), 'other, then the record changes back');
    end;

    [Test]
    procedure AssignedWhole()
    var
        Rec: Record "LT MRC Row";
        Cur: Record "LT MRC Row";
        R: Text;
    begin
        Other(Rec, 1, 2);
        Cur := Rec;
        R := Cur.CurrentCompany() + '|' + Format(Cur.Pics.Count());
        Cur."No." := 5;
        Cur.Insert();
        Cur.Get(5);
        Assert.AreEqual('own|0 0', Same(R) + ' ' + Format(Cur.Pics.Count()), 'record assignment');
    end;

    [Test]
    procedure CopiedWhole()
    var
        Rec: Record "LT MRC Row";
        Cur: Record "LT MRC Row";
    begin
        Other(Rec, 1, 2);
        Cur.Copy(Rec);
        Assert.AreEqual('own|0', Same(Cur.CurrentCompany() + '|' + Format(Cur.Pics.Count())), 'Record.Copy');
    end;

    [Test]
    procedure FieldAssignedNotStored()
    var
        Rec: Record "LT MRC Row";
        Oth: Record "LT MRC Row";
        Back: Record "LT MRC Row";
        R: Text;
    begin
        Own(Rec, 1, 2);
        Oth.ChangeCompany(OtherCompany());
        Oth.Pics := Rec.Pics;
        R := Format(Oth.Pics.Count());
        Other(Oth, 1, 1);
        Back.Pics := Oth.Pics;
        Assert.AreEqual('0 0', R + ' ' + Format(Back.Pics.Count()), 'field assignment, nothing stored');
    end;

    [Test]
    procedure FindSetLoop()
    var
        Rec: Record "LT MRC Row";
        Oth: Record "LT MRC Row";
        R: Text;
    begin
        Own(Rec, 1, 2);
        Other(Oth, 1, 1);
        Oth.Init();
        Oth."No." := 2;
        Oth.Pics := Rec.Pics;
        Oth.Insert();
        Clear(Oth);
        Oth.ChangeCompany(OtherCompany());
        if Oth.FindSet() then
            repeat
                R += Format(Oth."No.") + ':' + Format(Oth.Pics.Count()) + ' ';
            until Oth.Next() = 0;
        Assert.AreEqual('1:1 2:0 own 2', R + 'own ' + Format(Rec.Pics.Count()), 'FindSet loop in the other company');
    end;

    [Test]
    procedure TemporaryCopies()
    var
        Rec: Record "LT MRC Row";
        Oth: Record "LT MRC Row";
        Temp: Record "LT MRC Row" temporary;
        R: Text;
    begin
        Own(Rec, 1, 2);
        Other(Oth, 1, 1);
        Temp := Oth;
        Temp.Insert();
        R := 'tempOfOther ' + Format(Temp.Pics.Count());
        Temp := Rec;
        R += ' tempOfOwn ' + Format(Temp.Pics.Count());
        Temp.ChangeCompany(OtherCompany());
        R += ' changed ' + Format(Temp.Pics.Count());
        Assert.AreEqual('tempOfOther 0 tempOfOwn 2 changed 0', R, 'temporary record');
    end;

    [Test]
    procedure TemporaryImport()
    var
        Temp: Record "LT MRC Row" temporary;
        Oth: Record "LT MRC Row";
        Rec: Record "LT MRC Row";
        R: Text;
    begin
        Clean();
        Import(Temp, 2);
        R := 'temp ' + Format(Temp.Pics.Count());
        Oth.ChangeCompany(OtherCompany());
        Oth."No." := 1;
        Oth.Pics := Temp.Pics;
        Oth.Insert();
        R += ' other ' + Format(Oth.Pics.Count());
        Rec."No." := 1;
        Rec.Pics := Temp.Pics;
        Rec.Insert();
        R += ' own ' + Format(Rec.Pics.Count());
        Assert.AreEqual('temp 2 other 0 own 2', R, 'ImportStream through a temporary record');
    end;

    [Test]
    procedure ItemAndMediaId()
    var
        Rec: Record "LT MRC Row";
        Oth: Record "LT MRC Row";
        Id: Guid;
        R: Text;
    begin
        Own(Rec, 1, 2);
        Oth.ChangeCompany(OtherCompany());
        Oth."No." := 1;
        Oth.Pics := Rec.Pics;
        Oth.Insert();
        Oth.Get(1);
        R := 'id ' + Format(Oth.Pics.MediaId() = Rec.Pics.MediaId(), 0, 2);
        asserterror Id := Oth.Pics.Item(1);
        Assert.AreEqual('id 1 item Argument was out of range: index.', R + ' item ' + GetLastErrorText(), 'same set id, no item');
    end;

    [Test]
    procedure ItemAnswers()
    var
        Rec: Record "LT MRC Row";
        Oth: Record "LT MRC Row";
        Same1: Boolean;
    begin
        Own(Rec, 1, 2);
        Oth.ChangeCompany(OtherCompany());
        Oth."No." := 1;
        Oth.Pics := Rec.Pics;
        Oth.Insert();
        Oth.Get(1);
        asserterror Same1 := Oth.Pics.Item(1) = Rec.Pics.Item(1);
        Assert.AreEqual('Argument was out of range: index.', GetLastErrorText(), 'Item through the other company');
    end;

    [Test]
    procedure SecondImport()
    var
        Rec: Record "LT MRC Row";
        Oth: Record "LT MRC Row";
        R: Text;
    begin
        Own(Rec, 1, 2);
        Oth.ChangeCompany(OtherCompany());
        Oth."No." := 1;
        Oth.Pics := Rec.Pics;
        Oth.Insert();
        Import(Oth, 1);
        Oth.Modify();
        R := 'sameid ' + Format(Oth.Pics.MediaId() = Rec.Pics.MediaId(), 0, 2);
        R += ' other ' + Format(Oth.Pics.Count());
        Rec.Get(1);
        R += ' own ' + Format(Rec.Pics.Count());
        Assert.AreEqual('sameid 1 other 1 own 2', R, 'second ImportStream through the other company');
    end;

    [Test]
    procedure ImportThenChange()
    var
        Rec: Record "LT MRC Row";
        Oth: Record "LT MRC Row";
        R: Text;
    begin
        Clean();
        Rec."No." := 1;
        Import(Rec, 1);
        Rec.ChangeCompany(OtherCompany());
        Rec.Insert();
        R := 'inserted ' + Format(Rec.Pics.Count());
        Oth.ChangeCompany(OtherCompany());
        Oth.Get(1);
        R += ' read ' + Format(Oth.Pics.Count());
        Assert.AreEqual('inserted 0 read 0', R, 'ImportStream, then the record changes company');
    end;

    [Test]
    procedure ThroughRecordRef()
    var
        Rec: Record "LT MRC Row";
        Oth: Record "LT MRC Row";
        Got: Record "LT MRC Row";
        RecRef: RecordRef;
        R: Text;
    begin
        Own(Rec, 1, 2);
        Other(Oth, 1, 1);
        RecRef.Open(Database::"LT MRC Row", false, OtherCompany());
        RecRef.FindFirst();
        RecRef.SetTable(Got);
        R := 'other ' + Same(Got.CurrentCompany() + '|' + Format(Got.Pics.Count()));
        RecRef.Close();
        RecRef.GetTable(Oth);
        Clear(Got);
        RecRef.SetTable(Got);
        R += ' gettable ' + Same(Got.CurrentCompany() + '|' + Format(Got.Pics.Count()));
        Assert.AreEqual('other own|0 gettable own|0', R, 'RecordRef.SetTable');
    end;

    [Test]
    procedure RemoveThere()
    var
        Rec: Record "LT MRC Row";
        Oth: Record "LT MRC Row";
        R: Text;
    begin
        Own(Rec, 1, 2);
        Oth.ChangeCompany(OtherCompany());
        Oth."No." := 1;
        Oth.Pics := Rec.Pics;
        Oth.Insert();
        R := 'removed ' + Format(Oth.Pics.Remove(Rec.Pics.Item(1)), 0, 2);
        Rec.Get(1);
        R += ' own ' + Format(Rec.Pics.Count());
        Assert.AreEqual('removed 0 own 2', R, 'Remove through the other company');
    end;

    [Test]
    procedure InsertThere()
    var
        Rec: Record "LT MRC Row";
        Oth: Record "LT MRC Row";
        Cur: Record "LT MRC Row";
        R: Text;
    begin
        Own(Rec, 1, 2);
        Oth.ChangeCompany(OtherCompany());
        Oth."No." := 1;
        Oth.Insert();
        R := 'inserted ' + Format(Oth.Pics.Insert(Rec.Pics.Item(1)), 0, 2);
        Oth.Modify();
        R += ' other ' + Format(Oth.Pics.Count());
        Cur."No." := 7;
        Cur.Pics := Oth.Pics;
        Cur.Insert();
        R += ' own ' + Format(Cur.Pics.Count());
        Assert.AreEqual('inserted 1 other 1 own 0', R, 'Insert through the other company');
    end;

    [Test]
    procedure ByValueAndByVar()
    var
        Rec: Record "LT MRC Row";
        Oth: Record "LT MRC Row";
    begin
        Own(Rec, 1, 2);
        Oth.ChangeCompany(OtherCompany());
        Oth."No." := 1;
        Oth.Pics := Rec.Pics;
        Oth.Insert();
        Assert.AreEqual('value 2 var 0 own 2', 'value ' + Format(ByValue(Oth)) + ' var ' + Format(ByVar(Oth)) + ' own ' + Format(ByValue(Rec)), 'parameter by value and by var');
    end;

    [Test]
    procedure ChangeToOwnName()
    var
        Rec: Record "LT MRC Row";
    begin
        Own(Rec, 1, 2);
        Rec.ChangeCompany(CopyStr(CompanyName(), 1, 30));
        Assert.AreEqual('2', Format(Rec.Pics.Count()), 'ChangeCompany to the own company');
    end;

    local procedure ByValue(Rec: Record "LT MRC Row"): Integer
    begin
        exit(Rec.Pics.Count());
    end;

    local procedure ByVar(var Rec: Record "LT MRC Row"): Integer
    begin
        exit(Rec.Pics.Count());
    end;

    local procedure Same(Value: Text): Text
    begin
        // the company names differ between servers
        if CopyStr(Value, 1, StrLen(CompanyName())) = CompanyName() then
            exit('own' + CopyStr(Value, StrLen(CompanyName()) + 1));
        exit('other' + CopyStr(Value, StrLen(OtherCompany()) + 1));
    end;

    local procedure OtherCompany(): Text[30]
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        exit(Company.Name);
    end;

    local procedure Clean()
    var
        Rec: Record "LT MRC Row";
    begin
        Rec.DeleteAll();
        Rec.ChangeCompany(OtherCompany());
        Rec.DeleteAll();
    end;

    // a row of the session's company with an imported set of N items, read back
    local procedure Own(var Rec: Record "LT MRC Row"; No: Integer; N: Integer)
    begin
        Clean();
        Clear(Rec);
        Rec."No." := No;
        Rec.Insert();
        Import(Rec, N);
        Rec.Modify();
        Commit();
        Rec.Get(No);
    end;

    // the same in the other company; the rows of the session's company stay
    local procedure Other(var Rec: Record "LT MRC Row"; No: Integer; N: Integer)
    begin
        Clear(Rec);
        Rec.ChangeCompany(OtherCompany());
        Rec.DeleteAll();
        Rec."No." := No;
        Rec.Insert();
        Import(Rec, N);
        Rec.Modify();
        Commit();
        Rec.Get(No);
    end;

    local procedure Import(var Rec: Record "LT MRC Row"; N: Integer)
    var
        Temp: Record "LT MRC Blob";
        OutS: OutStream;
        InS: InStream;
        I: Integer;
    begin
        for I := 1 to N do begin
            Clear(Temp);
            Temp.Data.CreateOutStream(OutS);
            OutS.WriteText('item' + Format(I));
            Temp.Data.CreateInStream(InS);
            Rec.Pics.ImportStream(InS, 'p');
        end;
    end;
}
