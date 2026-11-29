@IsTest
global class ContactFlowTest {
	@TestSetup
	public static void testSetup() {
		final String taskSubject = 'Initial Consultation with Client';

		List<Account> accounts = new List<Account>();
		accounts.add(new Account(
			Name = 'Inactive without Task',
			Active__c = 'No'
		));
		accounts.add(new Account(Name = 'Inactive with Task', Active__c = 'No'));
		accounts.add(new Account(Name = 'Active', Active__c = 'Yes'));
		insert accounts;

		List<Contact> contacts = new List<Contact>();
		contacts.add(new Contact(
			FirstName = 'No Task',
			LastName = 'Inactive Acc without Task',
			AccountId = accounts[0].Id
		));
		contacts.add(new Contact(
			FirstName = 'One Task',
			LastName = 'Inactive Acc with Task',
			AccountId = accounts[1].Id
		));
		contacts.add(new Contact(
			FirstName = 'No Task',
			LastName = 'Active Account',
			AccountId = accounts[2].Id
		));

		Task task = new Task(
			WhatId = accounts[1].Id,
			Subject = taskSubject
		);

		List<SObject> recordsToInsert = new List<SObject>();
		recordsToInsert.add(task);
		recordsToInsert.addAll(contacts);

		insert recordsToInsert;

		// Must run, because during TestSetup, tested Flow is Active and creates Task, breaking the path we want to test.
		delete [
			SELECT
				Id
			FROM
				Task
			WHERE
				Subject = :taskSubject AND
				Id != :task.Id
		];
	}

	@IsTest
	static void checkIfSetupCreated() {
		List<Account> accounts = [
			SELECT
				Id,
				Name,
				Active__c
			FROM
				Account
		];
		Assert.areEqual(3, accounts.size(), 'Should create Accounts for Tests');
	}
}
