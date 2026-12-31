// Area: the row an XmlPort export reads after a trigger of a table element changed the group 1 filters: it is read under the
//   set as it stands after the trigger, from the current position. The value: "pre" + the held row in OnPreXmlItem, "row" per
//   row in OnAfterGetRecord, "after" + the held row in a text element that follows the table element, "par" + parent id / held
//   row in the parent table element, "post" + the held row in OnPostXmlPort.
//   Table "REC FG1 G1 Row" (declared in RECFG1SetChanges.Codeunit.al), rows 1 to 5: Flag = even, Tag = 6 - Id, Dec = Id,
//   Name = 'N' + Id.
//   Test ResetRows(N) gives rows 1 to N.
// Test ReadAfterChange_ names: port (no: the table element has OnAfterGetRecord only; na: also OnPreXmlItem; np: also a
//   following text element) _ format _ parent (Text: a text element; TOnce, TMany: a table element over two rows with
//   MaxOccurs Once or unbounded; Root: the table element is the root) _ MaxOccurs of the element.
//   Cell names: port _ rows _ Row (normal) or Skip (currXMLport.Skip() on the first row) _ F (Flag = true at the start) or A
//   (no set) _ change in the first OnAfterGetRecord: Same (none), Back (removed), Add (Flag = true set).
// Test ChangeBeforeFirstRead: the change is made in OnPreXmlItem; cells Back (removed) and Repl (Flag = false).
// BC versions: 28.5 (two equal runs with a standalone app); checked in this form on 27.5, 28.5 and 29.0

codeunit 63332 "REC FG1 R7 RA Set"
{
    SingleInstance = true;

    var
        Seen: Text;
        Calls: Integer;
        Skips: Integer;

    procedure Reset()
    begin
        ResetRows(5);
    end;

    procedure ResetRows(RowCount: Integer)
    var
        R: Record "REC FG1 G1 Row";
        P: Record "REC FG1 R7 Par";
        I: Integer;
    begin
        Act('clear');
        R.Reset();
        R.DeleteAll();
        for I := 1 to RowCount do begin
            R.Init();
            R.Id := I;
            R.Flag := I mod 2 = 0;
            R.Tag := 6 - I;
            R.Dec := I;
            R.Name := 'N' + Format(I);
            R.Insert();
        end;
        P.DeleteAll();
        for I := 1 to 2 do begin
            P.Init();
            P.Id := I;
            P.Insert();
        end;
        Seen := '';
        Calls := 0;
        Skips := 0;
        Commit();
    end;

    procedure Add(T: Text)
    begin
        Seen += T + ' ';
    end;

    procedure First(): Boolean
    begin
        Calls += 1;
        exit(Calls = 1);
    end;

    procedure FirstRow(): Boolean
    begin
        Skips += 1;
        exit(Skips = 1);
    end;

    procedure Result(): Text
    begin
        exit(Seen);
    end;

    procedure Act(What: Text)
    var
        R: Record "REC FG1 G1 Row";
    begin
        R.FilterGroup(1);
        case What of
            'clear':
                begin
                    R.SetRange(Flag);
                    R.SetRange(Tag);
                    R.SetRange(Dec);
                    R.SetRange(Name);
                end;
            'flag':
                R.SetRange(Flag, true);
            'unflag':
                R.SetRange(Flag);
            'dec3':
                R.SetRange(Dec, 3);
            'dec13':
                R.SetRange(Dec, 1, 3);
            'dec35':
                R.SetRange(Dec, 3, 5);
            'undec':
                R.SetRange(Dec);
            'name3':
                R.SetRange(Name, 'N3');
            'noflag':
                R.SetRange(Flag, false);
            'tag1':
                R.SetRange(Tag, 1);
            'tag3':
                R.SetRange(Tag, 3);
            'tag5':
                R.SetRange(Tag, 5);
        end;
        R.FilterGroup(0);
    end;

    procedure Acts(List: Text)
    var
        Part: Text;
    begin
        foreach Part in List.Split(',') do
            if Part <> '' then
                Act(Part);
    end;
}

xmlport 63325 "REC FG1 R7 np Xml Text Once"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                MaxOccurs = Once;
                fieldelement(Id; Rows.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('row' + Format(Rows.Id));
                    if S.First() then
                        S.Acts(InRow);
                    if DoSkip and S.FirstRow() then
                        currXMLport.Skip();
                end;
            }
            textelement(After)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('after' + Format(Rows.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R7 RA Set";
    begin
        S.Add('post' + Format(Rows.Id));
    end;

    var
        InRow: Text;
        DoSkip: Boolean;

    procedure Change(List: Text; Skip: Boolean)
    begin
        InRow := List;
        DoSkip := Skip;
    end;
}

xmlport 63326 "REC FG1 R7 np Xml TOnce Many"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Par; "REC FG1 R7 Par")
            {
                MaxOccurs = Once;
                fieldelement(P; Par.Id) { }
                tableelement(Rows; "REC FG1 G1 Row")
            {
                
                fieldelement(Id; Rows.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('row' + Format(Rows.Id));
                    if S.First() then
                        S.Acts(InRow);
                    if DoSkip and S.FirstRow() then
                        currXMLport.Skip();
                end;
            }
            textelement(After)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('after' + Format(Rows.Id));
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('par' + Format(Par.Id) + '/' + Format(Rows.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R7 RA Set";
    begin
        S.Add('post' + Format(Rows.Id));
    end;

    var
        InRow: Text;
        DoSkip: Boolean;

    procedure Change(List: Text; Skip: Boolean)
    begin
        InRow := List;
        DoSkip := Skip;
    end;
}

xmlport 63327 "REC FG1 R7 na Xml Text Once"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                MaxOccurs = Once;
                fieldelement(Id; Rows.Id) { }

                trigger OnPreXmlItem()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('pre' + Format(Rows.Id));
                end;

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('row' + Format(Rows.Id));
                    if S.First() then
                        S.Acts(InRow);
                    if DoSkip and S.FirstRow() then
                        currXMLport.Skip();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R7 RA Set";
    begin
        S.Add('post' + Format(Rows.Id));
    end;

    var
        InRow: Text;
        DoSkip: Boolean;

    procedure Change(List: Text; Skip: Boolean)
    begin
        InRow := List;
        DoSkip := Skip;
    end;
}

xmlport 63328 "REC FG1 R7 na Xml Root Once"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        tableelement(Rows; "REC FG1 G1 Row")
            {
                MaxOccurs = Once;
                fieldelement(Id; Rows.Id) { }

                trigger OnPreXmlItem()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('pre' + Format(Rows.Id));
                end;

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('row' + Format(Rows.Id));
                    if S.First() then
                        S.Acts(InRow);
                    if DoSkip and S.FirstRow() then
                        currXMLport.Skip();
                end;
            }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R7 RA Set";
    begin
        S.Add('post' + Format(Rows.Id));
    end;

    var
        InRow: Text;
        DoSkip: Boolean;

    procedure Change(List: Text; Skip: Boolean)
    begin
        InRow := List;
        DoSkip := Skip;
    end;
}

xmlport 63329 "REC FG1 R7 no Xml Text Once"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                MaxOccurs = Once;
                fieldelement(Id; Rows.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('row' + Format(Rows.Id));
                    if S.First() then
                        S.Acts(InRow);
                    if DoSkip and S.FirstRow() then
                        currXMLport.Skip();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R7 RA Set";
    begin
        S.Add('post' + Format(Rows.Id));
    end;

    var
        InRow: Text;
        DoSkip: Boolean;

    procedure Change(List: Text; Skip: Boolean)
    begin
        InRow := List;
        DoSkip := Skip;
    end;
}

xmlport 63330 "REC FG1 R7 no Xml Text Many"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                
                fieldelement(Id; Rows.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('row' + Format(Rows.Id));
                    if S.First() then
                        S.Acts(InRow);
                    if DoSkip and S.FirstRow() then
                        currXMLport.Skip();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R7 RA Set";
    begin
        S.Add('post' + Format(Rows.Id));
    end;

    var
        InRow: Text;
        DoSkip: Boolean;

    procedure Change(List: Text; Skip: Boolean)
    begin
        InRow := List;
        DoSkip := Skip;
    end;
}

xmlport 63331 "REC FG1 R7 no Xml TMany Once"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Par; "REC FG1 R7 Par")
            {
                
                fieldelement(P; Par.Id) { }
                tableelement(Rows; "REC FG1 G1 Row")
            {
                MaxOccurs = Once;
                fieldelement(Id; Rows.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('row' + Format(Rows.Id));
                    if S.First() then
                        S.Acts(InRow);
                    if DoSkip and S.FirstRow() then
                        currXMLport.Skip();
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('par' + Format(Par.Id) + '/' + Format(Rows.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R7 RA Set";
    begin
        S.Add('post' + Format(Rows.Id));
    end;

    var
        InRow: Text;
        DoSkip: Boolean;

    procedure Change(List: Text; Skip: Boolean)
    begin
        InRow := List;
        DoSkip := Skip;
    end;
}

xmlport 63332 "REC FG1 R7 no Text Text Once"
{
    Direction = Export;
    UseRequestPage = false;
    Format = VariableText;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                MaxOccurs = Once;
                fieldelement(Id; Rows.Id) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('row' + Format(Rows.Id));
                    if S.First() then
                        S.Acts(InRow);
                    if DoSkip and S.FirstRow() then
                        currXMLport.Skip();
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R7 RA Set";
    begin
        S.Add('post' + Format(Rows.Id));
    end;

    var
        InRow: Text;
        DoSkip: Boolean;

    procedure Change(List: Text; Skip: Boolean)
    begin
        InRow := List;
        DoSkip := Skip;
    end;
}

xmlport 63333 "REC FG1 R7 Xml Text Once"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                MaxOccurs = Once;
                fieldelement(Id; Rows.Id) { }
                trigger OnPreXmlItem()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('pre' + Format(Rows.Id));
                    if AtPre then
                        if S.First() then
                            S.Acts(InRow);
                end;

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('row' + Format(Rows.Id));
                    if not AtPre then
                        if S.First() then
                            S.Acts(InRow);
                    if DoSkip and S.FirstRow() then
                        currXMLport.Skip();
                end;
            }
            textelement(After)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R7 RA Set";
                begin
                    S.Add('after' + Format(Rows.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R7 RA Set";
    begin
        S.Add('post' + Format(Rows.Id));
    end;

    var
        InRow: Text;
        AtPre: Boolean;
        DoSkip: Boolean;

    procedure Change(List: Text; Pre: Boolean; Skip: Boolean)
    begin
        InRow := List;
        AtPre := Pre;
        DoSkip := Skip;
    end;
}

codeunit 63333 "REC FG1 R7 Read Ahead Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReadAfterChange_no_Xml_Text_Once()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'no_Xml_Text_Once_3_Row_F_Same', noXmlTextOnce(3, 'flag', '', false), 'row2 post2 ');
        Check(Observer, 'no_Xml_Text_Once_3_Row_F_Back', noXmlTextOnce(3, 'flag', 'unflag', false), 'row2 post3 ');
        Check(Observer, 'no_Xml_Text_Once_3_Skip_F_Back', noXmlTextOnce(3, 'flag', 'unflag', true), 'row2 post3 ');
        Check(Observer, 'no_Xml_Text_Once_3_Row_A_Add', noXmlTextOnce(3, '', 'flag', false), 'row1 post2 ');
        Check(Observer, 'no_Xml_Text_Once_45_Row_F_Same', noXmlTextOnce(45, 'flag', '', false), 'row2 post4 ');
        Check(Observer, 'no_Xml_Text_Once_45_Row_F_Back', noXmlTextOnce(45, 'flag', 'unflag', false), 'row2 post3 ');
        Check(Observer, 'no_Xml_Text_Once_1_Row_A_Add', noXmlTextOnce(1, '', 'flag', false), 'row1 post1 ');
        Observer.Verify();
    end;

    [Test]
    procedure ReadAfterChange_no_Xml_Text_Many()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'no_Xml_Text_Many_3_Row_F_Same', noXmlTextMany(3, 'flag', '', false), 'row2 post2 ');
        Check(Observer, 'no_Xml_Text_Many_3_Row_F_Back', noXmlTextMany(3, 'flag', 'unflag', false), 'row2 row3 post3 ');
        Check(Observer, 'no_Xml_Text_Many_3_Row_A_Add', noXmlTextMany(3, '', 'flag', false), 'row1 row2 post2 ');
        Check(Observer, 'no_Xml_Text_Many_45_Row_F_Back', noXmlTextMany(45, 'flag', 'unflag', false), 'row2 row3 row4 row5 row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 row21 row22 row23 row24 row25 row26 row27 row28 row29 row30 row31 row32 row33 row34 row35 row36 row37 row38 row39 row40 row41 row42 row43 row44 row45 post45 ');
        Observer.Verify();
    end;

    [Test]
    procedure ReadAfterChange_na_Xml_Text_Once()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'na_Xml_Text_Once_3_Row_F_Same', naXmlTextOnce(3, 'flag', '', false), 'pre0 row2 post2 ');
        Check(Observer, 'na_Xml_Text_Once_3_Row_F_Back', naXmlTextOnce(3, 'flag', 'unflag', false), 'pre0 row2 post3 ');
        Check(Observer, 'na_Xml_Text_Once_3_Skip_F_Back', naXmlTextOnce(3, 'flag', 'unflag', true), 'pre0 row2 post3 ');
        Check(Observer, 'na_Xml_Text_Once_2_Row_F_Back', naXmlTextOnce(2, 'flag', 'unflag', false), 'pre0 row2 post2 ');
        Observer.Verify();
    end;

    [Test]
    procedure ReadAfterChange_np_Xml_Text_Once()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'np_Xml_Text_Once_3_Row_F_Same', npXmlTextOnce(3, 'flag', '', false), 'row2 after2 post2 ');
        Check(Observer, 'np_Xml_Text_Once_3_Row_F_Back', npXmlTextOnce(3, 'flag', 'unflag', false), 'row2 after3 post3 ');
        Check(Observer, 'np_Xml_Text_Once_45_Row_F_Back', npXmlTextOnce(45, 'flag', 'unflag', false), 'row2 after3 post3 ');
        Observer.Verify();
    end;

    [Test]
    procedure ReadAfterChange_np_Xml_TOnce_Many()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'np_Xml_TOnce_Many_3_Row_F_Same', npXmlTOnceMany(3, 'flag', '', false), 'par1/0 row2 after2 post2 ');
        Check(Observer, 'np_Xml_TOnce_Many_3_Row_F_Back', npXmlTOnceMany(3, 'flag', 'unflag', false), 'par1/0 row2 row3 after3 post3 ');
        Observer.Verify();
    end;

    [Test]
    procedure ReadAfterChange_no_Xml_TMany_Once()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'no_Xml_TMany_Once_3_Row_F_Same', noXmlTManyOnce(3, 'flag', '', false), 'par1/0 row2 par2/2 row2 post2 ');
        Check(Observer, 'no_Xml_TMany_Once_3_Row_F_Back', noXmlTManyOnce(3, 'flag', 'unflag', false), 'par1/0 row2 par2/3 row1 post2 ');
        Check(Observer, 'no_Xml_TMany_Once_3_Row_A_Add', noXmlTManyOnce(3, '', 'flag', false), 'par1/0 row1 par2/2 row2 post2 ');
        Observer.Verify();
    end;

    [Test]
    procedure ReadAfterChange_no_Text_Text_Once()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'no_Text_Text_Once_3_Row_F_Same', noTextTextOnce(3, 'flag', '', false), 'row2 post2 ');
        Check(Observer, 'no_Text_Text_Once_3_Row_F_Back', noTextTextOnce(3, 'flag', 'unflag', false), 'row2 post3 ');
        Observer.Verify();
    end;

    [Test]
    procedure ReadAfterChange_na_Xml_Root_Once()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'na_Xml_Root_Once_3_Row_F_Same', naXmlRootOnce(3, 'flag', '', false), 'pre0 row2 post2 ');
        Check(Observer, 'na_Xml_Root_Once_3_Row_F_Back', naXmlRootOnce(3, 'flag', 'unflag', false), 'pre0 row2 post3 ');
        Check(Observer, 'na_Xml_Root_Once_45_Row_F_Back', naXmlRootOnce(45, 'flag', 'unflag', false), 'pre0 row2 post3 ');
        Observer.Verify();
    end;

    [Test]
    procedure ChangeBeforeFirstRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Xml_Text_Once_Pre_Row_F_Back', PreChange('unflag'), 'pre0 row1 after2 post2 ');
        Check(Observer, 'Xml_Text_Once_Pre_Row_F_Repl', PreChange('noflag'), 'pre0 row1 after3 post3 ');
        Observer.Verify();
    end;

    local procedure noXmlTextOnce(Rows: Integer; Start: Text; Change: Text; Skip: Boolean): Text
    var
        S: Codeunit "REC FG1 R7 RA Set";
        V: XmlPort "REC FG1 R7 no Xml Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        S.ResetRows(Rows);
        S.Acts(Start);
        Blob.Data.CreateOutStream(Os);
        V.Change(Change, Skip);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result());
    end;

    local procedure noXmlTextMany(Rows: Integer; Start: Text; Change: Text; Skip: Boolean): Text
    var
        S: Codeunit "REC FG1 R7 RA Set";
        V: XmlPort "REC FG1 R7 no Xml Text Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        S.ResetRows(Rows);
        S.Acts(Start);
        Blob.Data.CreateOutStream(Os);
        V.Change(Change, Skip);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result());
    end;

    local procedure naXmlTextOnce(Rows: Integer; Start: Text; Change: Text; Skip: Boolean): Text
    var
        S: Codeunit "REC FG1 R7 RA Set";
        V: XmlPort "REC FG1 R7 na Xml Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        S.ResetRows(Rows);
        S.Acts(Start);
        Blob.Data.CreateOutStream(Os);
        V.Change(Change, Skip);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result());
    end;

    local procedure npXmlTextOnce(Rows: Integer; Start: Text; Change: Text; Skip: Boolean): Text
    var
        S: Codeunit "REC FG1 R7 RA Set";
        V: XmlPort "REC FG1 R7 np Xml Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        S.ResetRows(Rows);
        S.Acts(Start);
        Blob.Data.CreateOutStream(Os);
        V.Change(Change, Skip);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result());
    end;

    local procedure npXmlTOnceMany(Rows: Integer; Start: Text; Change: Text; Skip: Boolean): Text
    var
        S: Codeunit "REC FG1 R7 RA Set";
        V: XmlPort "REC FG1 R7 np Xml TOnce Many";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        S.ResetRows(Rows);
        S.Acts(Start);
        Blob.Data.CreateOutStream(Os);
        V.Change(Change, Skip);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result());
    end;

    local procedure noXmlTManyOnce(Rows: Integer; Start: Text; Change: Text; Skip: Boolean): Text
    var
        S: Codeunit "REC FG1 R7 RA Set";
        V: XmlPort "REC FG1 R7 no Xml TMany Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        S.ResetRows(Rows);
        S.Acts(Start);
        Blob.Data.CreateOutStream(Os);
        V.Change(Change, Skip);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result());
    end;

    local procedure noTextTextOnce(Rows: Integer; Start: Text; Change: Text; Skip: Boolean): Text
    var
        S: Codeunit "REC FG1 R7 RA Set";
        V: XmlPort "REC FG1 R7 no Text Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        S.ResetRows(Rows);
        S.Acts(Start);
        Blob.Data.CreateOutStream(Os);
        V.Change(Change, Skip);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result());
    end;

    local procedure naXmlRootOnce(Rows: Integer; Start: Text; Change: Text; Skip: Boolean): Text
    var
        S: Codeunit "REC FG1 R7 RA Set";
        V: XmlPort "REC FG1 R7 na Xml Root Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        S.ResetRows(Rows);
        S.Acts(Start);
        Blob.Data.CreateOutStream(Os);
        V.Change(Change, Skip);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result());
    end;

    local procedure PreChange(Change: Text): Text
    var
        S: Codeunit "REC FG1 R7 RA Set";
        V: XmlPort "REC FG1 R7 Xml Text Once";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        S.Reset();
        S.Acts('flag');
        Blob.Data.CreateOutStream(Os);
        V.Change(Change, true, false);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result());
    end;

    local procedure Check(var Observer: Codeunit "Probe Observer"; CellName: Text; Got: Text; Want: Text)
    begin
        Observer.Observe(CellName, Got);
        Observer.Expect(CellName, Want);
    end;
}
