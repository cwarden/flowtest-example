# Flow Test Example

A Salesforce DX project with one record-triggered flow and one flow test of it. The flow
test takes its data from an Apex class ("isolated test data", API version 66.0). The
project is small enough to read in full, and it runs with
[aer](https://github.com/octoberswimmer/aer-dist) without an org.

## Contents

| Path under `force-app/main/default` | What it is |
|---|---|
| `flows/Contact_After_Save_Followup.flow-meta.xml` | An after-save flow on Contact, run when a Contact is created. It creates an initial consultation follow-up Task. |
| `flowtests/Contact_After_Save_Followup_Create_Task_on_Account_when_Inactive.flowtest-meta.xml` | The flow test. |
| `classes/ContactFlowTest.cls` | The Apex class the flow test names as its data source. |
| `objects/Account/fields/Active__c.field-meta.xml` | The Account picklist (`Yes`, `No`) that the flow and the class read. |

## How the flow test gets its data

The flow test names `ContactFlowTest` in `flowTestDataSources`. The records that the
class's `@TestSetup` method inserts are the only records the flow test sees:

- three Accounts: `Inactive without Task`, `Inactive with Task` and `Active`;
- one Contact for each Account;
- one Task on the `Inactive with Task` Account.

The flow under test is active while the setup method runs, so it runs for each Contact the
method inserts and creates Tasks. The method deletes those Tasks at its end, which leaves
the data in the state the test needs.

## How the flow test picks its triggering record

The test declares `LastName` as the field that identifies a Contact
(`isolatedObjectExternalKeys`) and gives the value in its `jsonValue`:

```json
{"fields": {"LastName": "Inactive Acc without Task"}, "attributes": {"type": "Contact"}}
```

The value must be the full value of the field, in the same case. A prefix such as
`Inactive Acc` selects no record, and a test that selects no record ends with an error
instead of a pass or a failure.

The test then asserts that the element `Create_Initial_Consultation_Task_for_Inactive_Account`
was visited and that it produced a record.

## Run it with aer

```
aer test force-app
```

```
PASS ContactFlowTest.checkIfSetupCreated
PASS FlowTesting.Contact_After_Save_Followup.Contact_After_Save_Followup_Create_Task_on_Account_when_Inactive

Ran 2 tests: 2 passed, 0 failed
```

The flow test is named as Salesforce names it, `FlowTesting.<Flow>.<Test>`, and can be
selected by that name or by its file:

```
aer test force-app -f 'FlowTesting.Contact_After_Save_Followup.*'
aer test force-app/main/default/flowtests/Contact_After_Save_Followup_Create_Task_on_Account_when_Inactive.flowtest-meta.xml
```

## Notes for an org

- The class is `global` and its `@TestSetup` method is `public`. A deployed flow test runs
  with that, in a namespaced org as well. Flow Builder in a namespaced org lists a class
  as an Apex test setup only when the method is `global` too, so make it `global` if the
  test is to be edited there.
- The flow test lists the flow versions it applies to (`flowTestFlowVersions`). An org runs
  a flow test only for the versions it lists, so a test that does not list the org's active
  version of the flow is not run.
