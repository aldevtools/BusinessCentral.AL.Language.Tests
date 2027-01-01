// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Subscribers of the probe tests/al-language/events/subscriber-by-id/SubscriberByIdOtherDependencyTests.al:
//   codeunits 98501 (static) and 98503 (manual) subscribe to events of codeunit 98918 "EVT SubById XA Publisher", which XApp A declares.
//   Second letter of a tag: I = the attribute names the publisher by its object id, N = by its name.
// BC versions: 27 - 29

codeunit 98501 "EVT SubById XB Subscribers"
{
    [EventSubscriber(ObjectType::Codeunit, 98918, 'OnPlain', '', false, false)]
    local procedure ByIdPlain(var Log: Text)
    begin
        Log += 'BI;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT SubById XA Publisher", 'OnPlain', '', false, false)]
    local procedure ByNamePlain(var Log: Text)
    begin
        Log += 'BN;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 98918, 'OnBusiness', '', false, false)]
    local procedure ByIdBusiness(var Log: Text)
    begin
        Log += 'BI;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT SubById XA Publisher", 'OnBusiness', '', false, false)]
    local procedure ByNameBusiness(var Log: Text)
    begin
        Log += 'BN;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 98918, 'OnSender', '', false, false)]
    local procedure ByIdSender(Sender: Codeunit "EVT SubById XA Publisher"; var Log: Text)
    begin
        Log += 'BI(' + Sender.Name() + ');';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT SubById XA Publisher", 'OnSender', '', false, false)]
    local procedure ByNameSender(Sender: Codeunit "EVT SubById XA Publisher"; var Log: Text)
    begin
        Log += 'BN(' + Sender.Name() + ');';
    end;

    // Declared out of name order, and the forms alternate in name order: Alpha by id, Bravo by name, Mike by id, Zulu by name.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT SubById XA Publisher", 'OnMixed', '', false, false)]
    local procedure ZuluMixed(var Log: Text)
    begin
        Log += 'Zulu;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 98918, 'OnMixed', '', false, false)]
    local procedure AlphaMixed(var Log: Text)
    begin
        Log += 'Alpha;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 98918, 'OnMixed', '', false, false)]
    local procedure MikeMixed(var Log: Text)
    begin
        Log += 'Mike;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT SubById XA Publisher", 'OnMixed', '', false, false)]
    local procedure BravoMixed(var Log: Text)
    begin
        Log += 'Bravo;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 98918, 'OnSkip', '', false, true)]
    local procedure ByIdFalseTrue(var Log: Text)
    begin
        Log += 'BIFT;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 98918, 'OnSkip', '', true, false)]
    local procedure ByIdTrueFalse(var Log: Text)
    begin
        Log += 'BITF;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT SubById XA Publisher", 'OnSkip', '', false, true)]
    local procedure ByNameFalseTrue(var Log: Text)
    begin
        Log += 'BNFT;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT SubById XA Publisher", 'OnSkip', '', true, false)]
    local procedure ByNameTrueFalse(var Log: Text)
    begin
        Log += 'BNTF;';
    end;
}

codeunit 98503 "EVT SubById XB Manual"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, 98918, 'OnPlain', '', false, false)]
    local procedure ByIdPlain(var Log: Text)
    begin
        Log += 'BMI;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"EVT SubById XA Publisher", 'OnPlain', '', false, false)]
    local procedure ByNamePlain(var Log: Text)
    begin
        Log += 'BMN;';
    end;
}
