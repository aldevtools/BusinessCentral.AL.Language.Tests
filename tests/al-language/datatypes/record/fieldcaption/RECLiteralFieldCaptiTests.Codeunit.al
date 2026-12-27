// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldcaption-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27.5+

using System.Reflection;

codeunit 51883 "REC LiteralFieldCapti Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure LiteralFieldCaptionReadsUseOneResolution()
    var
        Row: Record "Probe Literal Caption Row";
        Pg: TestPage "Probe Literal Caption Page";
        Subscriber: Codeunit "Probe Caption Subscriber";
        AtOpen: Integer;
        FirstCaption: Text;
        SecondCaption: Text;
        ThirdCaption: Text;
    begin
        Initialize();
        Row.Id := 1;
        Row.Insert();
        BindSubscription(Subscriber);
        Pg.OpenEdit();
        AtOpen := Subscriber.Count();
        FirstCaption := Pg.Payload.Caption();
        SecondCaption := Pg.Payload.Caption();
        Pg.EditValue.SetValue('X');
        ThirdCaption := Pg.Payload.Caption();
        if (FirstCaption <> 'Literal1') or (SecondCaption <> FirstCaption) or (ThirdCaption <> FirstCaption) or (Subscriber.Count() <> 1) then
            Error('Caption observation: %1|%2|%3|%4|%5', AtOpen, FirstCaption, SecondCaption, ThirdCaption, Subscriber.Count());
        Pg.Close();
        UnbindSubscription(Subscriber);
    end;

    [Test]
    procedure ListPart_SetValue_MixedCaptionFields_ResolvesOnce()
    var
        Doc: TestPage "REC Mixed Document";
        Log: Codeunit "REC Mixed Log";
        Line: Record "REC Mixed Line";
        AfterHeader: Text;
        AtFirst: Text;
        AtSecond: Text;
        Value: Decimal;
    begin
        Initialize();
        Log.Take();
        Doc.OpenNew();
        Doc.Id.SetValue('D01');
        AfterHeader := Log.Take();
        Value := 10;
        Doc.Lines.Token.SetValue('ONE');
        Doc.Lines.Entry1.SetValue(Value);
        Doc.Lines.Entry2.SetValue(Value);
        AtFirst := Log.Take();
        Doc.Lines.New();
        Value := 20;
        Doc.Lines.Token.SetValue('TWO');
        Doc.Lines.Entry1.SetValue(Value);
        Doc.Lines.Entry2.SetValue(Value);
        AtSecond := Log.Take();
        Doc.Lines.New();
        Doc.Close();

        if (AfterHeader <>
                '[Cell1][Cell2][Cell3][Cell4][Cell5][Cell6]' +
                '[Cell1,Edited][Cell2,Edited][Cell3,Edited][Cell4,Edited][Cell5,Edited][Cell6,Edited]' +
                '[Cell1,Flag][Cell2,Flag][Cell3,Flag][Cell4,Flag][Cell5,Flag][Cell6,Flag]') or
           (AtFirst <> '') or (AtSecond <> '')
        then
            Error('Resolver after header [%1], first line [%2], second line [%3].', AfterHeader, AtFirst, AtSecond);
        Line.SetRange(Parent, 'D01');
        if Line.Count() <> 2 then
            Error('Expected two lines, got %1.', Line.Count());
        Line.FindFirst();
        if Line.Flag1 or Line.Flag2 or (Line.Entry1 <> 10) or (Line.Entry2 <> 10) then
            Error('First line amounts were %1 and %2.', Line.Entry1, Line.Entry2);
        Line.FindLast();
        if Line.Flag1 or Line.Flag2 or (Line.Entry1 <> 20) or (Line.Entry2 <> 20) then
            Error('Second line amounts were %1 and %2.', Line.Entry1, Line.Entry2);
    end;

    local procedure Initialize()
    var
        ProbeTable1: Record "Probe Literal Caption Row";
        Header: Record "REC Mixed Header";
        Line: Record "REC Mixed Line";
    begin
        Line.DeleteAll();
        Header.DeleteAll();
        ProbeTable1.DeleteAll();
    end;
}
