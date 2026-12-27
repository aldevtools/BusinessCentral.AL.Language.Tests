// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/application/system-application/codeunit/system.security.encryption.rsa
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); System Application codeunits "Cryptography Management", "Signature Key", RSA and RSACryptoServiceProvider
// Probe (al-runner issue 11501): the AL error text and code when the key XML given to the RSA functions of the System Application is broken.
//   The System Application passes the key to FromXmlString outside a TryFunction, so the .NET error reaches AL. Valid keys are made at run time.
//   Test name: <call>_<key>_<outcome>.
//   Call CmSignPss: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream).
//   Call CmSign: Cryptography Management.SignData(Text, key, SHA256, OutStream).
//   Call CmVerify: "Signature Key".FromXmlString(key), then Cryptography Management.VerifyData(Text, "Signature Key", SHA256, InStream).
//   Call RsaSign: RSA.SignData.
//   Call RsaVerify: RSA.VerifyData.
//   Call RsaEncrypt: RSA.Encrypt.
//   Call RsaDecrypt: RSA.Decrypt.
//   Call CspSign: RSACryptoServiceProvider.SignData.
//   Call CspVerify: RSACryptoServiceProvider.VerifyData.
//   Call CspEncrypt: RSACryptoServiceProvider.Encrypt.
//   Call CspDecrypt: RSACryptoServiceProvider.Decrypt.
//   Key Empty: an empty text.
//   Key Blank: one space.
//   Key PlainText: text that is not XML.
//   Key NotClosed: XML without the end tag.
//   Key OtherRoot: the elements of a valid public key in another root element.
//   Key RootOnly: the root element without content.
//   Key UnknownChild: the root element with an unknown element only.
//   Key NoModulus: a public key without Modulus.
//   Key ModulusNotBase64: a Modulus that is not Base64.
//   Key NoExponent: a public key without Exponent.
//   Key ExponentNotBase64: an Exponent that is not Base64.
//   Key DNotBase64: a public key with a D that is not Base64.
//   Key PublicOnly: a valid public key.
//   Key Valid: a valid private key (control).
//   Raises_*: the statement under asserterror instead of in a TryFunction.
//   *_RoundTrip: Verify gets the signature, and Decrypt the cipher text, that the Sign or Encrypt call made with the same key. In the other
//     Verify tests the signature is the text 'abc'.
// Results (BC 27.5, 28.5 and 29.0 gave the same values, on Linux containers):
//   A text that is not XML, and an empty one: "The provided XML could not be read." A key without a Modulus or Exponent element: an error about the
//     encoding of that parameter. A part that is not Base64: the error of the Base-64 conversion. The text starts with "A call to
//     System.Security.Cryptography.<class>.FromXmlString failed with this message:", and the code is DotNetInvoke with the name of the exception.
//   The class is RSAWrapper for codeunit RSA and for the call with a padding, RSACryptoServiceProvider for the others.
//   Not confirmed by BC yet: the *_RoundTrip_* tests and RsaEncrypt_OtherRoot_*.
// Not measured: errors with a text of the operating system's crypto library. These are a signature with a public key only, a Modulus that is empty or
//   three bytes long, a D without the primes, and Decrypt of data that no key encrypted. They need a reading on Windows too.
// BC versions: 27, 28, 29

codeunit 80090 "NET RSA Key Xml Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure NewPublicKey() PublicKey: Text
    var
        RSACryptoServiceProvider: Codeunit RSACryptoServiceProvider;
        PrivateKey: SecretText;
    begin
        RSACryptoServiceProvider.CreateRSAKeyPair(PublicKey, PrivateKey);
    end;

    local procedure NewPrivateKey(): SecretText
    var
        RSA: Codeunit RSA;
    begin
        RSA.InitializeRSA(2048);
        exit(RSA.ToSecretXmlString(true));
    end;

    local procedure KeyOf(Shape: Text): SecretText
    var
        KeyText: Text;
    begin
        if Shape = 'Valid' then
            exit(NewPrivateKey());
        KeyText := KeyTextOf(Shape);
        exit(KeyText);
    end;

    local procedure KeyTextOf(Shape: Text): Text
    var
        Pub: Text;
    begin
        Pub := NewPublicKey();
        case Shape of
            'Empty':
                exit('');
            'Blank':
                exit(' ');
            'PlainText':
                exit('abc');
            'NotClosed':
                exit('<RSAKeyValue>');
            'OtherRoot':
                exit(ReplaceIn(Pub, 'RSAKeyValue', 'OtherKey'));
            'RootOnly':
                exit('<RSAKeyValue/>');
            'UnknownChild':
                exit('<RSAKeyValue><Invalid>Data</Invalid></RSAKeyValue>');
            'NoModulus':
                exit('<RSAKeyValue><Exponent>AQAB</Exponent></RSAKeyValue>');
            'ModulusNotBase64':
                exit('<RSAKeyValue><Modulus>!!!</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>');
            'NoExponent':
                exit(ReplaceIn(Pub, '<Exponent>AQAB</Exponent>', ''));
            'ExponentNotBase64':
                exit(ReplaceIn(Pub, 'AQAB</Exponent>', '!!!</Exponent>'));
            'DNotBase64':
                exit(ReplaceIn(Pub, '</RSAKeyValue>', '<D>!!!</D></RSAKeyValue>'));
            'PublicOnly':
                exit(Pub);
        end;
        Error('Unknown key shape %1', Shape);
    end;

    local procedure ReplaceIn(KeyText: Text; OldText: Text; NewText: Text): Text
    begin
        if not KeyText.Contains(OldText) then
            Error('The public key does not contain %1', OldText);
        exit(KeyText.Replace(OldText, NewText));
    end;

    local procedure WriteText(var Blob: Codeunit "Temp Blob")
    var
        OutStr: OutStream;
    begin
        Blob.CreateOutStream(OutStr);
        OutStr.WriteText('abc');
    end;

    [TryFunction]
    local procedure TryCall(CallName: Text; KeyXml: SecretText; var InBlob: Codeunit "Temp Blob"; var SignatureBlob: Codeunit "Temp Blob"; var OutBlob: Codeunit "Temp Blob"; var Outcome: Text)
    begin
        DoCall(CallName, KeyXml, InBlob, SignatureBlob, OutBlob, Outcome);
    end;

    local procedure DoCall(CallName: Text; KeyXml: SecretText; var InBlob: Codeunit "Temp Blob"; var SignatureBlob: Codeunit "Temp Blob"; var OutBlob: Codeunit "Temp Blob"; var Outcome: Text)
    var
        CryptographyManagement: Codeunit "Cryptography Management";
        RSA: Codeunit RSA;
        RSACryptoServiceProvider: Codeunit RSACryptoServiceProvider;
        SignatureKey: Codeunit "Signature Key";
        InStr: InStream;
        InStr2: InStream;
        OutStr: OutStream;
        Verified: Boolean;
    begin
        InBlob.CreateInStream(InStr);
        SignatureBlob.CreateInStream(InStr2);
        OutBlob.CreateOutStream(OutStr);
        case CallName of
            'CmSignPss':
                CryptographyManagement.SignData('abc', KeyXml, Enum::"Hash Algorithm"::SHA256, Enum::"RSA Signature Padding"::Pss, OutStr);
            'CmSign':
                CryptographyManagement.SignData('abc', KeyXml, Enum::"Hash Algorithm"::SHA256, OutStr);
            'CmVerify':
                begin
                    SignatureKey.FromXmlString(KeyXml);
                    Verified := CryptographyManagement.VerifyData('abc', SignatureKey, Enum::"Hash Algorithm"::SHA256, InStr2);
                end;
            'RsaSign':
                RSA.SignData(KeyXml, InStr, Enum::"Hash Algorithm"::SHA256, Enum::"RSA Signature Padding"::Pss, OutStr);
            'RsaVerify':
                Verified := RSA.VerifyData(KeyXml, InStr, Enum::"Hash Algorithm"::SHA256, Enum::"RSA Signature Padding"::Pss, InStr2);
            'RsaEncrypt':
                RSA.Encrypt(KeyXml, InStr, true, OutStr);
            'RsaDecrypt':
                RSA.Decrypt(KeyXml, InStr, true, OutStr);
            'CspSign':
                RSACryptoServiceProvider.SignData(KeyXml, InStr, Enum::"Hash Algorithm"::SHA256, OutStr);
            'CspVerify':
                Verified := RSACryptoServiceProvider.VerifyData(KeyXml, InStr, Enum::"Hash Algorithm"::SHA256, InStr2);
            'CspEncrypt':
                RSACryptoServiceProvider.Encrypt(KeyXml, InStr, true, OutStr);
            'CspDecrypt':
                RSACryptoServiceProvider.Decrypt(KeyXml, InStr, true, OutStr);
        end;
        Outcome := 'length ' + Format(OutBlob.Length()) + ' verified ' + Format(Verified, 0, 9);
    end;

    local procedure ObserveCall(CallName: Text; Shape: Text; var Observer: Codeunit "Probe Observer")
    var
        InBlob: Codeunit "Temp Blob";
        OutBlob: Codeunit "Temp Blob";
    begin
        WriteText(InBlob);
        ObserveOne(CallName, KeyOf(Shape), InBlob, InBlob, OutBlob, Observer);
    end;

    local procedure ObserveRoundTrip(FirstCall: Text; SecondCall: Text; var Observer: Codeunit "Probe Observer")
    var
        InBlob: Codeunit "Temp Blob";
        FirstBlob: Codeunit "Temp Blob";
        OutBlob: Codeunit "Temp Blob";
        KeyXml: SecretText;
        Outcome: Text;
    begin
        WriteText(InBlob);
        KeyXml := KeyOf('Valid');
        DoCall(FirstCall, KeyXml, InBlob, InBlob, FirstBlob, Outcome);
        if SecondCall.EndsWith('Decrypt') then
            ObserveOne(SecondCall, KeyXml, FirstBlob, FirstBlob, OutBlob, Observer)
        else
            ObserveOne(SecondCall, KeyXml, InBlob, FirstBlob, OutBlob, Observer);
    end;

    local procedure ObserveOne(CallName: Text; KeyXml: SecretText; var InBlob: Codeunit "Temp Blob"; var SignatureBlob: Codeunit "Temp Blob"; var OutBlob: Codeunit "Temp Blob"; var Observer: Codeunit "Probe Observer")
    var
        Outcome: Text;
    begin
        ClearLastError();
        if TryCall(CallName, KeyXml, InBlob, SignatureBlob, OutBlob, Outcome) then
            Observer.Observe('result', Outcome)
        else
            Observer.ObserveError('error');
    end;

    [Test]
    procedure CmSignPss_Empty_XmlNotRead()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream) with an empty text: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'Empty', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CmSignPss_Blank_XmlNotRead()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream) with one space: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'Blank', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CmSignPss_PlainText_XmlNotRead()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream) with text that is not XML: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'PlainText', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CmSignPss_NotClosed_XmlNotRead()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream) with XML without the end tag: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'NotClosed', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CmSignPss_RootOnly_ModulusMissing()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream) with the root element without content: error about the encoding of the Modulus parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'RootOnly', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CmSignPss_UnknownChild_ModulusMissing()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream) with the root element with an unknown element only: error about the encoding of the Modulus parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'UnknownChild', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CmSignPss_NoModulus_ModulusMissing()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream) with a public key without Modulus: error about the encoding of the Modulus parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'NoModulus', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CmSignPss_ModulusNotBase64_NotBase64()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream) with a Modulus that is not Base64: error about a text that is not Base-64.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'ModulusNotBase64', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The input is not a valid Base-64 string as it contains a non-base 64 character, more than two padding characters, or an illegal character among the padding characters.');
        Observer.Expect('error|code', 'DotNetInvoke:Format');
        Observer.Verify();
    end;

    [Test]
    procedure CmSignPss_NoExponent_ExponentMissing()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream) with a public key without Exponent: error about the encoding of the Exponent parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'NoExponent', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Exponent'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CmSignPss_ExponentNotBase64_NotBase64()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream) with an Exponent that is not Base64: error about a text that is not Base-64.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'ExponentNotBase64', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The input is not a valid Base-64 string as it contains a non-base 64 character, more than two padding characters, or an illegal character among the padding characters.');
        Observer.Expect('error|code', 'DotNetInvoke:Format');
        Observer.Verify();
    end;

    [Test]
    procedure CmSignPss_DNotBase64_NotBase64()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream) with a public key with a D that is not Base64: error about a text that is not Base-64.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'DNotBase64', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The input is not a valid Base-64 string as it contains a non-base 64 character, more than two padding characters, or an illegal character among the padding characters.');
        Observer.Expect('error|code', 'DotNetInvoke:Format');
        Observer.Verify();
    end;

    [Test]
    procedure CmSignPss_Valid_Length256()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream) with a valid private key (control): no error, and 256 bytes of output.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'Valid', Observer);
        Observer.Expect('result', 'length 256 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure RsaEncrypt_OtherRoot_Length256()
    // CLAIM: RSA.Encrypt with the elements of a valid public key in another root element: no error, and 256 bytes of output.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaEncrypt', 'OtherRoot', Observer);
        Observer.Expect('result', 'length 256 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure CmSign_Empty_XmlNotRead()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, OutStream) with an empty text: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSign', 'Empty', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CmSign_PlainText_XmlNotRead()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, OutStream) with text that is not XML: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSign', 'PlainText', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CmSign_UnknownChild_ModulusMissing()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, OutStream) with the root element with an unknown element only: error about the encoding of the Modulus parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSign', 'UnknownChild', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CmSign_ModulusNotBase64_NotBase64()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, OutStream) with a Modulus that is not Base64: error about a text that is not Base-64.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSign', 'ModulusNotBase64', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The input is not a valid Base-64 string as it contains a non-base 64 character, more than two padding characters, or an illegal character among the padding characters.');
        Observer.Expect('error|code', 'DotNetInvoke:Format');
        Observer.Verify();
    end;

    [Test]
    procedure CmSign_Valid_Length256()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, OutStream) with a valid private key (control): no error, and 256 bytes of output.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSign', 'Valid', Observer);
        Observer.Expect('result', 'length 256 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure CmVerify_Empty_XmlNotRead()
    // CLAIM: "Signature Key".FromXmlString(key), then Cryptography Management.VerifyData(Text, "Signature Key", SHA256, InStream) with an empty text: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmVerify', 'Empty', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CmVerify_PlainText_XmlNotRead()
    // CLAIM: "Signature Key".FromXmlString(key), then Cryptography Management.VerifyData(Text, "Signature Key", SHA256, InStream) with text that is not XML: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmVerify', 'PlainText', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CmVerify_UnknownChild_ModulusMissing()
    // CLAIM: "Signature Key".FromXmlString(key), then Cryptography Management.VerifyData(Text, "Signature Key", SHA256, InStream) with the root element with an unknown element only: error about the encoding of the Modulus parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmVerify', 'UnknownChild', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CmVerify_ModulusNotBase64_NotBase64()
    // CLAIM: "Signature Key".FromXmlString(key), then Cryptography Management.VerifyData(Text, "Signature Key", SHA256, InStream) with a Modulus that is not Base64: error about a text that is not Base-64.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmVerify', 'ModulusNotBase64', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The input is not a valid Base-64 string as it contains a non-base 64 character, more than two padding characters, or an illegal character among the padding characters.');
        Observer.Expect('error|code', 'DotNetInvoke:Format');
        Observer.Verify();
    end;

    [Test]
    procedure CmVerify_PublicOnly_NotVerified()
    // CLAIM: "Signature Key".FromXmlString(key), then Cryptography Management.VerifyData(Text, "Signature Key", SHA256, InStream) with a valid public key: no error, and the signature is not verified.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmVerify', 'PublicOnly', Observer);
        Observer.Expect('result', 'length 0 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure CmVerify_Valid_NotVerified()
    // CLAIM: "Signature Key".FromXmlString(key), then Cryptography Management.VerifyData(Text, "Signature Key", SHA256, InStream) with a valid private key (control): no error, and the signature is not verified.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmVerify', 'Valid', Observer);
        Observer.Expect('result', 'length 0 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure RsaSign_Empty_XmlNotRead()
    // CLAIM: RSA.SignData with an empty text: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaSign', 'Empty', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure RsaSign_PlainText_XmlNotRead()
    // CLAIM: RSA.SignData with text that is not XML: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaSign', 'PlainText', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure RsaSign_UnknownChild_ModulusMissing()
    // CLAIM: RSA.SignData with the root element with an unknown element only: error about the encoding of the Modulus parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaSign', 'UnknownChild', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure RsaSign_ModulusNotBase64_NotBase64()
    // CLAIM: RSA.SignData with a Modulus that is not Base64: error about a text that is not Base-64.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaSign', 'ModulusNotBase64', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The input is not a valid Base-64 string as it contains a non-base 64 character, more than two padding characters, or an illegal character among the padding characters.');
        Observer.Expect('error|code', 'DotNetInvoke:Format');
        Observer.Verify();
    end;

    [Test]
    procedure RsaSign_Valid_Length256()
    // CLAIM: RSA.SignData with a valid private key (control): no error, and 256 bytes of output.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaSign', 'Valid', Observer);
        Observer.Expect('result', 'length 256 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure RsaVerify_Empty_XmlNotRead()
    // CLAIM: RSA.VerifyData with an empty text: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaVerify', 'Empty', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure RsaVerify_PlainText_XmlNotRead()
    // CLAIM: RSA.VerifyData with text that is not XML: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaVerify', 'PlainText', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure RsaVerify_UnknownChild_ModulusMissing()
    // CLAIM: RSA.VerifyData with the root element with an unknown element only: error about the encoding of the Modulus parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaVerify', 'UnknownChild', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure RsaVerify_ModulusNotBase64_NotBase64()
    // CLAIM: RSA.VerifyData with a Modulus that is not Base64: error about a text that is not Base-64.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaVerify', 'ModulusNotBase64', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The input is not a valid Base-64 string as it contains a non-base 64 character, more than two padding characters, or an illegal character among the padding characters.');
        Observer.Expect('error|code', 'DotNetInvoke:Format');
        Observer.Verify();
    end;

    [Test]
    procedure RsaVerify_PublicOnly_NotVerified()
    // CLAIM: RSA.VerifyData with a valid public key: no error, and the signature is not verified.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaVerify', 'PublicOnly', Observer);
        Observer.Expect('result', 'length 0 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure RsaVerify_Valid_NotVerified()
    // CLAIM: RSA.VerifyData with a valid private key (control): no error, and the signature is not verified.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaVerify', 'Valid', Observer);
        Observer.Expect('result', 'length 0 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure RsaEncrypt_Empty_XmlNotRead()
    // CLAIM: RSA.Encrypt with an empty text: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaEncrypt', 'Empty', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure RsaEncrypt_PlainText_XmlNotRead()
    // CLAIM: RSA.Encrypt with text that is not XML: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaEncrypt', 'PlainText', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure RsaEncrypt_UnknownChild_ModulusMissing()
    // CLAIM: RSA.Encrypt with the root element with an unknown element only: error about the encoding of the Modulus parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaEncrypt', 'UnknownChild', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure RsaEncrypt_ModulusNotBase64_NotBase64()
    // CLAIM: RSA.Encrypt with a Modulus that is not Base64: error about a text that is not Base-64.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaEncrypt', 'ModulusNotBase64', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The input is not a valid Base-64 string as it contains a non-base 64 character, more than two padding characters, or an illegal character among the padding characters.');
        Observer.Expect('error|code', 'DotNetInvoke:Format');
        Observer.Verify();
    end;

    [Test]
    procedure RsaEncrypt_PublicOnly_Length256()
    // CLAIM: RSA.Encrypt with a valid public key: no error, and 256 bytes of output.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaEncrypt', 'PublicOnly', Observer);
        Observer.Expect('result', 'length 256 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure RsaEncrypt_Valid_Length256()
    // CLAIM: RSA.Encrypt with a valid private key (control): no error, and 256 bytes of output.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaEncrypt', 'Valid', Observer);
        Observer.Expect('result', 'length 256 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure RsaDecrypt_Empty_XmlNotRead()
    // CLAIM: RSA.Decrypt with an empty text: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaDecrypt', 'Empty', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure RsaDecrypt_PlainText_XmlNotRead()
    // CLAIM: RSA.Decrypt with text that is not XML: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaDecrypt', 'PlainText', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure RsaDecrypt_UnknownChild_ModulusMissing()
    // CLAIM: RSA.Decrypt with the root element with an unknown element only: error about the encoding of the Modulus parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaDecrypt', 'UnknownChild', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure RsaDecrypt_ModulusNotBase64_NotBase64()
    // CLAIM: RSA.Decrypt with a Modulus that is not Base64: error about a text that is not Base-64.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaDecrypt', 'ModulusNotBase64', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The input is not a valid Base-64 string as it contains a non-base 64 character, more than two padding characters, or an illegal character among the padding characters.');
        Observer.Expect('error|code', 'DotNetInvoke:Format');
        Observer.Verify();
    end;

    [Test]
    procedure CspSign_Empty_XmlNotRead()
    // CLAIM: RSACryptoServiceProvider.SignData with an empty text: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspSign', 'Empty', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CspSign_PlainText_XmlNotRead()
    // CLAIM: RSACryptoServiceProvider.SignData with text that is not XML: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspSign', 'PlainText', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CspSign_UnknownChild_ModulusMissing()
    // CLAIM: RSACryptoServiceProvider.SignData with the root element with an unknown element only: error about the encoding of the Modulus parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspSign', 'UnknownChild', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CspSign_ModulusNotBase64_NotBase64()
    // CLAIM: RSACryptoServiceProvider.SignData with a Modulus that is not Base64: error about a text that is not Base-64.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspSign', 'ModulusNotBase64', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The input is not a valid Base-64 string as it contains a non-base 64 character, more than two padding characters, or an illegal character among the padding characters.');
        Observer.Expect('error|code', 'DotNetInvoke:Format');
        Observer.Verify();
    end;

    [Test]
    procedure CspSign_Valid_Length256()
    // CLAIM: RSACryptoServiceProvider.SignData with a valid private key (control): no error, and 256 bytes of output.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspSign', 'Valid', Observer);
        Observer.Expect('result', 'length 256 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure CspVerify_Empty_XmlNotRead()
    // CLAIM: RSACryptoServiceProvider.VerifyData with an empty text: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspVerify', 'Empty', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CspVerify_PlainText_XmlNotRead()
    // CLAIM: RSACryptoServiceProvider.VerifyData with text that is not XML: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspVerify', 'PlainText', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CspVerify_UnknownChild_ModulusMissing()
    // CLAIM: RSACryptoServiceProvider.VerifyData with the root element with an unknown element only: error about the encoding of the Modulus parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspVerify', 'UnknownChild', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CspVerify_ModulusNotBase64_NotBase64()
    // CLAIM: RSACryptoServiceProvider.VerifyData with a Modulus that is not Base64: error about a text that is not Base-64.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspVerify', 'ModulusNotBase64', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The input is not a valid Base-64 string as it contains a non-base 64 character, more than two padding characters, or an illegal character among the padding characters.');
        Observer.Expect('error|code', 'DotNetInvoke:Format');
        Observer.Verify();
    end;

    [Test]
    procedure CspVerify_PublicOnly_NotVerified()
    // CLAIM: RSACryptoServiceProvider.VerifyData with a valid public key: no error, and the signature is not verified.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspVerify', 'PublicOnly', Observer);
        Observer.Expect('result', 'length 0 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure CspVerify_Valid_NotVerified()
    // CLAIM: RSACryptoServiceProvider.VerifyData with a valid private key (control): no error, and the signature is not verified.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspVerify', 'Valid', Observer);
        Observer.Expect('result', 'length 0 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure CspEncrypt_Empty_XmlNotRead()
    // CLAIM: RSACryptoServiceProvider.Encrypt with an empty text: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspEncrypt', 'Empty', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CspEncrypt_PlainText_XmlNotRead()
    // CLAIM: RSACryptoServiceProvider.Encrypt with text that is not XML: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspEncrypt', 'PlainText', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CspEncrypt_UnknownChild_ModulusMissing()
    // CLAIM: RSACryptoServiceProvider.Encrypt with the root element with an unknown element only: error about the encoding of the Modulus parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspEncrypt', 'UnknownChild', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CspEncrypt_ModulusNotBase64_NotBase64()
    // CLAIM: RSACryptoServiceProvider.Encrypt with a Modulus that is not Base64: error about a text that is not Base-64.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspEncrypt', 'ModulusNotBase64', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The input is not a valid Base-64 string as it contains a non-base 64 character, more than two padding characters, or an illegal character among the padding characters.');
        Observer.Expect('error|code', 'DotNetInvoke:Format');
        Observer.Verify();
    end;

    [Test]
    procedure CspEncrypt_PublicOnly_Length256()
    // CLAIM: RSACryptoServiceProvider.Encrypt with a valid public key: no error, and 256 bytes of output.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspEncrypt', 'PublicOnly', Observer);
        Observer.Expect('result', 'length 256 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure CspEncrypt_Valid_Length256()
    // CLAIM: RSACryptoServiceProvider.Encrypt with a valid private key (control): no error, and 256 bytes of output.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspEncrypt', 'Valid', Observer);
        Observer.Expect('result', 'length 256 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure CspDecrypt_Empty_XmlNotRead()
    // CLAIM: RSACryptoServiceProvider.Decrypt with an empty text: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspDecrypt', 'Empty', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CspDecrypt_PlainText_XmlNotRead()
    // CLAIM: RSACryptoServiceProvider.Decrypt with text that is not XML: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspDecrypt', 'PlainText', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CspDecrypt_UnknownChild_ModulusMissing()
    // CLAIM: RSACryptoServiceProvider.Decrypt with the root element with an unknown element only: error about the encoding of the Modulus parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspDecrypt', 'UnknownChild', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure CspDecrypt_ModulusNotBase64_NotBase64()
    // CLAIM: RSACryptoServiceProvider.Decrypt with a Modulus that is not Base64: error about a text that is not Base-64.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspDecrypt', 'ModulusNotBase64', Observer);
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSACryptoServiceProvider.FromXmlString failed with this message: The input is not a valid Base-64 string as it contains a non-base 64 character, more than two padding characters, or an illegal character among the padding characters.');
        Observer.Expect('error|code', 'DotNetInvoke:Format');
        Observer.Verify();
    end;

    [Test]
    procedure CmVerify_RoundTrip_Verified()
    // CLAIM: "Signature Key".FromXmlString(key), then Cryptography Management.VerifyData(Text, "Signature Key", SHA256, InStream) on the output of the call CmSign with the same valid key: the signature is verified.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRoundTrip('CmSign', 'CmVerify', Observer);
        Observer.Expect('result', 'length 0 verified true');
        Observer.Verify();
    end;

    [Test]
    procedure RsaVerify_RoundTrip_Verified()
    // CLAIM: RSA.VerifyData on the output of the call RsaSign with the same valid key: the signature is verified.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRoundTrip('RsaSign', 'RsaVerify', Observer);
        Observer.Expect('result', 'length 0 verified true');
        Observer.Verify();
    end;

    [Test]
    procedure CspVerify_RoundTrip_Verified()
    // CLAIM: RSACryptoServiceProvider.VerifyData on the output of the call CspSign with the same valid key: the signature is verified.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRoundTrip('CspSign', 'CspVerify', Observer);
        Observer.Expect('result', 'length 0 verified true');
        Observer.Verify();
    end;

    [Test]
    procedure RsaDecrypt_RoundTrip_Length3()
    // CLAIM: RSA.Decrypt on the output of the call RsaEncrypt with the same valid key: no error, and 3 bytes of output.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRoundTrip('RsaEncrypt', 'RsaDecrypt', Observer);
        Observer.Expect('result', 'length 3 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure CspDecrypt_RoundTrip_Length3()
    // CLAIM: RSACryptoServiceProvider.Decrypt on the output of the call CspEncrypt with the same valid key: no error, and 3 bytes of output.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRoundTrip('CspEncrypt', 'CspDecrypt', Observer);
        Observer.Expect('result', 'length 3 verified false');
        Observer.Verify();
    end;

    [Test]
    procedure Raises_CmSignPss_Empty_XmlNotRead()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream) with an empty text, under asserterror: error "The provided XML could not be read."
    var
        Observer: Codeunit "Probe Observer";
        InBlob: Codeunit "Temp Blob";
        OutBlob: Codeunit "Temp Blob";
        KeyXml: SecretText;
        Outcome: Text;
    begin
        KeyXml := KeyOf('Empty');
        WriteText(InBlob);
        ClearLastError();
        asserterror DoCall('CmSignPss', KeyXml, InBlob, InBlob, OutBlob, Outcome);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: The provided XML could not be read.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;

    [Test]
    procedure Raises_CmSignPss_UnknownChild_ModulusMissing()
    // CLAIM: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream) with the root element with an unknown element only, under asserterror: error about the encoding of the Modulus parameter.
    var
        Observer: Codeunit "Probe Observer";
        InBlob: Codeunit "Temp Blob";
        OutBlob: Codeunit "Temp Blob";
        KeyXml: SecretText;
        Outcome: Text;
    begin
        KeyXml := KeyOf('UnknownChild');
        WriteText(InBlob);
        ClearLastError();
        asserterror DoCall('CmSignPss', KeyXml, InBlob, InBlob, OutBlob, Outcome);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'A call to System.Security.Cryptography.RSAWrapper.FromXmlString failed with this message: Input string does not contain a valid encoding of the ''RSA'' ''Modulus'' parameter.');
        Observer.Expect('error|code', 'DotNetInvoke:Cryptographic');
        Observer.Verify();
    end;
}
