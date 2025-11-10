# Setup

1. Edit the ca.conf with your desiretd names, etc. For our initial test we will skip the CRL
```bash
./01-setup.ca.sh "YourName CA Test" --no-crl
```
2. You should now have a ca certificate assuming all worked.
3. Paste in AWS credentials for sufficient rights, administrator CLI environment variables can work
4. Set up the AWS trust
```bash
./02-setup-aws-trust.sh "YourName CA Test"
```
5. At this point you need to have significant AWS rights, administrator is best, past in your
temporary credentials for the account
6. Set up roles and certs
```bash
./03-setup-roles-and-cert.sh us-east-1 "YourName CA Test"
```
7. Test using the cert that we get temporary access credentials
```bash
./04-test-assume-role.sh us-east-1 "YourName CA Test"
```

8. You will now run a daemon to serve credentials and open a second window to test using them:
```bash
./10-serve-credentials.sh
```

9. We will run aws sts get-caller-identity to check everything is working as expected
```bash
./11-test-usage.sh
```
You'll notice that once you have the daemon running your only thing you need is to have the environment variable set point to it. 

NOTE for real setup:
* Set up the CRL hosting and use a CRL URL on step 01, i.e.
```bash
./01-setup.ca sh "YourName CA Test" "https://example.com/crl"
```
* In 03-setup-roles-and-cert.sh it writes a trust-policy.json which restricts
you to only a single certificate for this test. You'll want to read up on the policy
and make this appropraite for your use case - Or if a larger test remove the condition
string equals
