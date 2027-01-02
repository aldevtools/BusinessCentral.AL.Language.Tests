// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// local object: the test checks what these pages, tables, triggers and extensions themselves do to TestPage.Filter.SetFilter
// Extensions of the HXF cells (al-runner issue 8230) of the pages and tables of cross-app fixture A (HxfXaObjects.al). The tests are in the main
// app: tests/al-language/testpage/filters/ExtendedWorksheetFilterTests.al.

tableextension 52420 "XB HXF Ext Ext" extends "XA HXF Ext"
{
    fields
    {
        field(52419; "XB HXF Extra"; Code[20]) { DataClassification = SystemMetadata; }
    }

    trigger OnBeforeInsert()
    var
        Log: Codeunit "XA HXF Log";
    begin
        Log.Add('ExtOnBeforeInsert');
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "XA HXF Log";
    begin
        Log.Add('ExtOnAfterInsert');
    end;

    trigger OnBeforeModify()
    var
        Log: Codeunit "XA HXF Log";
    begin
        Log.Add('ExtOnBeforeModify');
    end;

    trigger OnAfterModify()
    var
        Log: Codeunit "XA HXF Log";
    begin
        Log.Add('ExtOnAfterModify');
    end;
}

tableextension 52422 "XB HXF Both Ext" extends "XA HXF Both"
{
    fields
    {
        field(52419; "XB HXF Extra"; Code[20]) { DataClassification = SystemMetadata; }
    }

    trigger OnBeforeInsert()
    var
        Log: Codeunit "XA HXF Log";
    begin
        Log.Add('ExtOnBeforeInsert');
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "XA HXF Log";
    begin
        Log.Add('ExtOnAfterInsert');
    end;

    trigger OnBeforeModify()
    var
        Log: Codeunit "XA HXF Log";
    begin
        Log.Add('ExtOnBeforeModify');
    end;

    trigger OnAfterModify()
    var
        Log: Codeunit "XA HXF Log";
    begin
        Log.Add('ExtOnAfterModify');
    end;
}

pageextension 52420 "XB HXF CtlExt Ext" extends "XA HXF Host CtlExt"
{
    layout
    {
        addlast(Lines)
        {
            field("XB HXF ExtraCtl"; ExtraVar) { ApplicationArea = All; }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action("XB HXF Action") { ApplicationArea = All; }
        }
    }

    var
        ExtraVar: Code[20];
}

pageextension 52421 "XB HXF TrigExt Ext" extends "XA HXF Host TrigExt"
{
    trigger OnOpenPage()
    var
        Log: Codeunit "XA HXF Log";
    begin
        Log.Add('OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "XA HXF Log";
    begin
        Log.Add('R:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XA HXF Log";
    begin
        Log.Add('C:' + Format(Rec.Id));
    end;
}

pageextension 52424 "XB HXF Both Ext" extends "XA HXF Host Both"
{
    layout
    {
        addlast(Lines)
        {
            field("XB HXF ExtraCtl"; Rec."XB HXF Extra") { ApplicationArea = All; }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action("XB HXF Action") { ApplicationArea = All; }
        }
    }
}

pageextension 52426 "XB HXF Part Ext" extends "XA HXF Part"
{
    layout
    {
        addlast(Content)
        {
            field("XB HXF DocCtl"; Rec.DocType) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "XA HXF Log";
    begin
        Log.Add('PX:' + Format(Rec.Id));
    end;
}
