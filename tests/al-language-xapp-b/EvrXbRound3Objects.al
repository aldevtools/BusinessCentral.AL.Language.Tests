table 54130 "XB EVR3Tab"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
    }
}

page 54131 "XB EVR3RC"
{
    PageType = RoleCenter;
    layout
    {
        area(RoleCenter) { }
    }
}

page 54132 "XB EVR3CD"
{
    PageType = ConfirmationDialog;
    layout
    {
        area(Content) { }
    }
}

page 54133 "XB EVR3HP"
{
    PageType = HeadlinePart;
    layout
    {
        area(Content) { }
    }
}

page 54134 "XB EVR3Card"
{
    PageType = Card;
    layout
    {
        area(Content) { }
    }
}

page 54135 "XB EVR3List"
{
    PageType = List;
    layout
    {
        area(Content) { }
    }
}

page 54136 "XB EVR3Doc"
{
    PageType = Document;
    layout
    {
        area(Content) { }
    }
}

page 54137 "XB EVR3Part"
{
    PageType = ListPart;
    layout
    {
        area(Content) { }
    }
}

report 54082 "XB EVR3Rep"
{
    ProcessingOnly = true;
}

tableextension 54081 "XB EVR3Tab Ext" extends "XB EVR3Tab"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnPublic(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;
}

reportextension 54130 "XB EVR3Rep Ext" extends "XB EVR3Rep"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnPublic(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;
}

pageextension 54131 "XB EVR3RC Ext" extends "XB EVR3RC"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnPublic(Log);
        OnBiz(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    procedure OnBiz(var Log: Text)
    begin
    end;
}

pageextension 54132 "XB EVR3CD Ext" extends "XB EVR3CD"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnPublic(Log);
        OnBiz(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    procedure OnBiz(var Log: Text)
    begin
    end;
}

pageextension 54133 "XB EVR3HP Ext" extends "XB EVR3HP"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnPublic(Log);
        OnBiz(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    procedure OnBiz(var Log: Text)
    begin
    end;
}

pageextension 54134 "XB EVR3Card Ext" extends "XB EVR3Card"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnPublic(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;
}

pageextension 54135 "XB EVR3List Ext" extends "XB EVR3List"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnPublic(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;
}

pageextension 54136 "XB EVR3Doc Ext" extends "XB EVR3Doc"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnPublic(Log);
        OnBiz(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    procedure OnBiz(var Log: Text)
    begin
    end;
}

pageextension 54137 "XB EVR3Part Ext" extends "XB EVR3Part"
{
    procedure RaiseAll(var Log: Text)
    begin
        OnPublic(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure OnPublic(var Log: Text)
    begin
    end;
}

pageextension 54138 "XB EVR3XRC Ext" extends "Business Manager Role Center"
{
    procedure PrbRaiseAll(var Log: Text)
    begin
        PrbOnPublic(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure PrbOnPublic(var Log: Text)
    begin
    end;
}

pageextension 54139 "XB EVR3XCD Ext" extends "Check Availability"
{
    procedure PrbRaiseAll(var Log: Text)
    begin
        PrbOnPublic(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure PrbOnPublic(var Log: Text)
    begin
    end;
}

pageextension 54130 "XB EVR3XHP Ext" extends "Headline RC Business Manager"
{
    procedure PrbRaiseAll(var Log: Text)
    begin
        PrbOnPublic(Log);
    end;

    [IntegrationEvent(false, false)]
    procedure PrbOnPublic(var Log: Text)
    begin
    end;
}
