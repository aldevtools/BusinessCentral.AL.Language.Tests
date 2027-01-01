// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Subscribers of XApp B in the xRec probe on Microsoft tables (main app test XRecMsTablesTests.al, the *_Sub* tests; al-runner issue 6924):
// OnBeforeInsertEvent and OnBeforeDeleteEvent of Sales Line, Sales Header, Item and Purchase Header. While the mode of "XA XSM Mode" starts
// with xsv., each runs one act on Rec (the mode names it) and then logs Rec: read a field, Validate the field the extensions log,
// Validate a second field, assign the field the extensions log, TestField of a key field, FieldCaption, FieldName and TableCaption.
// Nothing runs or logs in any other mode, so the other tests of the probe are not touched.

codeunit 54133 "XB XSV Subs"
{
    var
        Log: Codeunit "XA XSM Log";
        XsmMode: Codeunit "XA XSM Mode";

    [EventSubscriber(ObjectType::Table, Database::"Sales Line", OnBeforeInsertEvent, '', false, false)]
    local procedure SL_OnBeforeInsertEvent(var Rec: Record "Sales Line"; RunTrigger: Boolean)
    begin
        if not RunTrigger then
            exit;
        if not ActSL(Rec) then
            exit;
        Log.Add('S.SL.BIE r=' + ShowSL(Rec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Line", OnBeforeDeleteEvent, '', false, false)]
    local procedure SL_OnBeforeDeleteEvent(var Rec: Record "Sales Line"; RunTrigger: Boolean)
    begin
        if not RunTrigger then
            exit;
        if not ActSL(Rec) then
            exit;
        Log.Add('S.SL.BDE r=' + ShowSL(Rec));
    end;

    local procedure ActSL(var Rec: Record "Sales Line"): Boolean
    var
        Txt: Text;
    begin
        case XsmMode.GetMode() of
            'xsv.read':
                Txt := Rec."Description";
            'xsv.validate':
                Rec.Validate("Description", 'SUBV');
            'xsv.validate2':
                Rec.Validate("Description 2", 'SUB2');
            'xsv.assign':
                Rec."Description" := 'SUBA';
            'xsv.testfield':
                Rec.TestField("Document No.");
            'xsv.captions':
                Txt := Rec.FieldCaption("Description") + Rec.FieldName("Description") + Rec.TableCaption();
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure ShowSL(var Rec: Record "Sales Line"): Text
    begin
        exit(Format(Rec."Document Type") + '/' + Rec."Document No." + '/' + Format(Rec."Line No.") + '|' + Rec."Description" + '|' + Format(Rec."Shipment Date" = 0D));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", OnBeforeInsertEvent, '', false, false)]
    local procedure SH_OnBeforeInsertEvent(var Rec: Record "Sales Header"; RunTrigger: Boolean)
    begin
        if not RunTrigger then
            exit;
        if not ActSH(Rec) then
            exit;
        Log.Add('S.SH.BIE r=' + ShowSH(Rec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Header", OnBeforeDeleteEvent, '', false, false)]
    local procedure SH_OnBeforeDeleteEvent(var Rec: Record "Sales Header"; RunTrigger: Boolean)
    begin
        if not RunTrigger then
            exit;
        if not ActSH(Rec) then
            exit;
        Log.Add('S.SH.BDE r=' + ShowSH(Rec));
    end;

    local procedure ActSH(var Rec: Record "Sales Header"): Boolean
    var
        Txt: Text;
    begin
        case XsmMode.GetMode() of
            'xsv.read':
                Txt := Rec."Your Reference";
            'xsv.validate':
                Rec.Validate("Your Reference", 'SUBV');
            'xsv.validate2':
                Rec.Validate("Package Tracking No.", 'SUB2');
            'xsv.assign':
                Rec."Your Reference" := 'SUBA';
            'xsv.testfield':
                Rec.TestField("No.");
            'xsv.captions':
                Txt := Rec.FieldCaption("Your Reference") + Rec.FieldName("Your Reference") + Rec.TableCaption();
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure ShowSH(var Rec: Record "Sales Header"): Text
    begin
        exit(Format(Rec."Document Type") + '/' + Rec."No." + '|' + Rec."Your Reference" + '|' + Format(Rec."Document Date" = 0D));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Item", OnBeforeInsertEvent, '', false, false)]
    local procedure IT_OnBeforeInsertEvent(var Rec: Record "Item"; RunTrigger: Boolean)
    begin
        if not RunTrigger then
            exit;
        if not ActIT(Rec) then
            exit;
        Log.Add('S.IT.BIE r=' + ShowIT(Rec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Item", OnBeforeDeleteEvent, '', false, false)]
    local procedure IT_OnBeforeDeleteEvent(var Rec: Record "Item"; RunTrigger: Boolean)
    begin
        if not RunTrigger then
            exit;
        if not ActIT(Rec) then
            exit;
        Log.Add('S.IT.BDE r=' + ShowIT(Rec));
    end;

    local procedure ActIT(var Rec: Record "Item"): Boolean
    var
        Txt: Text;
    begin
        case XsmMode.GetMode() of
            'xsv.read':
                Txt := Rec."Description";
            'xsv.validate':
                Rec.Validate("Description", 'SUBV');
            'xsv.validate2':
                Rec.Validate("Description 2", 'SUB2');
            'xsv.assign':
                Rec."Description" := 'SUBA';
            'xsv.testfield':
                Rec.TestField("No.");
            'xsv.captions':
                Txt := Rec.FieldCaption("Description") + Rec.FieldName("Description") + Rec.TableCaption();
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure ShowIT(var Rec: Record "Item"): Text
    begin
        exit(Rec."No." + '|' + Rec."Description" + '|' + Format(Rec."Last Date Modified" = 0D));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Header", OnBeforeInsertEvent, '', false, false)]
    local procedure PH_OnBeforeInsertEvent(var Rec: Record "Purchase Header"; RunTrigger: Boolean)
    begin
        if not RunTrigger then
            exit;
        if not ActPH(Rec) then
            exit;
        Log.Add('S.PH.BIE r=' + ShowPH(Rec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Header", OnBeforeDeleteEvent, '', false, false)]
    local procedure PH_OnBeforeDeleteEvent(var Rec: Record "Purchase Header"; RunTrigger: Boolean)
    begin
        if not RunTrigger then
            exit;
        if not ActPH(Rec) then
            exit;
        Log.Add('S.PH.BDE r=' + ShowPH(Rec));
    end;

    local procedure ActPH(var Rec: Record "Purchase Header"): Boolean
    var
        Txt: Text;
    begin
        case XsmMode.GetMode() of
            'xsv.read':
                Txt := Rec."Your Reference";
            'xsv.validate':
                Rec.Validate("Your Reference", 'SUBV');
            'xsv.validate2':
                Rec.Validate("Vendor Order No.", 'SUB2');
            'xsv.assign':
                Rec."Your Reference" := 'SUBA';
            'xsv.testfield':
                Rec.TestField("No.");
            'xsv.captions':
                Txt := Rec.FieldCaption("Your Reference") + Rec.FieldName("Your Reference") + Rec.TableCaption();
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure ShowPH(var Rec: Record "Purchase Header"): Text
    begin
        exit(Format(Rec."Document Type") + '/' + Rec."No." + '|' + Rec."Your Reference" + '|' + Format(Rec."Document Date" = 0D));
    end;
}
