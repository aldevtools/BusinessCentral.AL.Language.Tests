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
    procedure ListPart_SetValue_SecondDecimalRow_NoRepeatResolution()
    var
        Doc: TestPage "REC Caption Document";
        Log: Codeunit "CCA Own Log";
        Line: Record "REC Caption Line";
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
        Doc.Lines.Amount.SetValue(Value);
        Doc.Lines.Price.SetValue(Value);
        AtFirst := Log.Take();
        Doc.Lines.New();
        Value := 20;
        Doc.Lines.Token.SetValue('TWO');
        Doc.Lines.Amount.SetValue(Value);
        Doc.Lines.Price.SetValue(Value);
        AtSecond := Log.Take();
        Doc.Lines.New();
        Doc.Close();

        if (AfterHeader <> '(CCAOCDoc|Amount|s)(CCAOCDoc|Price|s)') or (AtFirst <> 'none') or (AtSecond <> 'none') then
            Error('Resolver after header entry [%1], first line [%2], second line [%3].', AfterHeader, AtFirst, AtSecond);
        Line.SetRange(Parent, 'D01');
        if Line.Count() <> 2 then
            Error('Expected two lines, got %1.', Line.Count());
        Line.FindFirst();
        if (Line.Amount <> 10) or (Line.Price <> 10) then
            Error('First line amounts were %1 and %2.', Line.Amount, Line.Price);
        Line.FindLast();
        if (Line.Amount <> 20) or (Line.Price <> 20) then
            Error('Second line amounts were %1 and %2.', Line.Amount, Line.Price);
    end;

    local procedure Initialize()
    var
        ProbeTable1: Record "Probe Literal Caption Row";
        Header: Record "REC Caption Header";
        Line: Record "REC Caption Line";
    begin
        Line.DeleteAll();
        Header.DeleteAll();
        ProbeTable1.DeleteAll();
    end;
}
