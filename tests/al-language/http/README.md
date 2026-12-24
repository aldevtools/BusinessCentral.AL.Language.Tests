# http

HttpClient, HttpRequestMessage, HttpResponseMessage, HttpContent and HttpHeaders.

## Topics

- (area folder itself): 13 AL files that are about the area as a whole or were not given a topic yet.
- `../datatypes/httpclient/addcertificate/`, `../datatypes/httpclient/data-type/`, `../datatypes/httpclient/send/`, `../datatypes/httpclient/get/`, `../datatypes/httpclient/useservercertificatevalidation/`, `../datatypes/system/clear/`, `../datatypes/httpheaders/getsecretvalues/`: HttpClient and requests (11 AL files).
- `../datatypes/httpcontent/writefrom/`, `../datatypes/httpresponsemessage/content/`, `../datatypes/httpcontent/data-type/`, `../datatypes/httprequestmessage/content/`: HttpContent (2 AL files).
- `../datatypes/httpheaders/data-type/`, `../datatypes/httpcontent/data-type/`, `../datatypes/httpcontent/writefrom/`, `../datatypes/httpclient/defaultrequestheaders/`, `../datatypes/httpheaders/add/`, `../datatypes/cookie/data-type/`, `../datatypes/httpheaders/keys/`, `../datatypes/httpheaders/tryaddwithoutvalidation/`, `../datatypes/httpcontent/getheaders/`, `../datatypes/httpheaders/contains/`, `../datatypes/httprequestmessage/setcookie/`: HttpHeaders and cookies (23 AL files).
- `../datatypes/testhttprequestmessage/data-type/`: test HTTP request and response messages (1 AL file).

A new topic gets a line here in the same pull request (standing rule 8 in CONTRIBUTING.md).

## Shared fixtures used here

- codeunit 69160 "Probe Observer": 41 files

## Other apps

- Same area in other apps (only what cannot compile in the Cloud app): none.
- Must-not-compile cases (11, in `tests/must-not-compile/cases/`, listed by `tests/must-not-compile/areas.tsv`): `0124-http-status-code-299-is-not-valid`, `0229-httpclient-no-send2`, `0651-httpclient-defaultnetworkwindowsauth-cloud`, `0652-httpclient-windowsauth-text-cloud`, `0653-httpclient-windowsauth-secrettext-cloud`, `0990-httprequesttype-asinteger-and-integer-assign`, `1389-invalid-return-types`, `1800-http-mock-status-code-redirect`, `1801-http-mock-status-code-not-valid`, `2367-httpclient-timeout-compound-assign`, `2615-httpcontent-clear-result-used`.

## Adding a test

1. Search this area for a test that already pins the behavior. If one does, cite it and write nothing.
2. Add `[Test]` procedures at the end of the existing codeunit of the topic. Make a new codeunit only for a new topic.
3. Use the shared fixtures. A local object needs a `// local object: <reason>` line.
4. Name the folder after the topic, never after a writer, an issue or a batch.
5. Renaming a test or a codeunit, or renumbering a codeunit, needs a line in `tests/rename-map.tsv`. Read the standing rules in `CONTRIBUTING.md` first.
