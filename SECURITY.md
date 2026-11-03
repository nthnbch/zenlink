# Security Policy

## Supported Versions

We release patches for security vulnerabilities in the following versions:

| Version | Supported          |
| ------- | ------------------ |
| 1.1.x   | :white_check_mark: |
| 1.0.x   | :white_check_mark: |
| < 1.0   | :x:                |

## Reporting a Vulnerability

The ZenLink team takes security seriously. We appreciate your efforts to responsibly disclose your findings.

### How to Report

**Please DO NOT create a public GitHub issue for security vulnerabilities.**

Instead, please report security vulnerabilities by emailing:
- **Email**: security@zenlink.app (or create a private security advisory on GitHub)

### What to Include

Please include the following information in your report:

1. **Description**: Detailed description of the vulnerability
2. **Impact**: What can an attacker do with this vulnerability?
3. **Steps to Reproduce**: Detailed steps to reproduce the issue
4. **Affected Versions**: Which versions are affected?
5. **Proof of Concept**: If possible, include a PoC
6. **Suggested Fix**: If you have ideas for a fix

### Example Report

```
Subject: [SECURITY] Clipboard data leak vulnerability

Description:
I discovered that ZenLink may leak clipboard data under specific conditions...

Impact:
An attacker could potentially access clipboard contents by...

Steps to Reproduce:
1. Open ZenLink
2. Copy a URL with credentials
3. ...

Affected Versions:
All versions up to and including 1.1.0

Proof of Concept:
[Attach or describe PoC]

Suggested Fix:
Consider sanitizing clipboard data before...
```

## Response Timeline

- **Initial Response**: Within 48 hours
- **Assessment**: Within 7 days
- **Fix Timeline**: Depends on severity
  - Critical: Within 7 days
  - High: Within 14 days
  - Medium: Within 30 days
  - Low: Next regular release

## Disclosure Policy

- We request that you do not publicly disclose the vulnerability until we've had a chance to address it
- We will acknowledge your report within 48 hours
- We will keep you updated on the progress of fixing the vulnerability
- We will credit you in the release notes unless you prefer to remain anonymous

## Security Best Practices for Users

### Recommended Settings

1. **Keep ZenLink Updated**: Always use the latest version
2. **Domain Exclusions**: Use domain exclusions for sensitive internal sites
3. **Review Permissions**: Regularly review app permissions in System Settings
4. **Monitor Activity**: Check the activity log for unexpected behavior

### What ZenLink Does NOT Do

To protect your privacy and security, ZenLink:

- ❌ Does NOT send data to external servers
- ❌ Does NOT store URLs or clipboard history
- ❌ Does NOT track user behavior
- ❌ Does NOT require network access
- ❌ Does NOT collect analytics or telemetry

### Data Protection

ZenLink processes all URLs locally on your device:

1. **In-Memory Processing**: URLs are processed in memory only
2. **No Storage**: No clipboard data is written to disk
3. **No Logging**: No logs of URLs are kept
4. **No Network**: No network requests are made
5. **Sandbox Compatible**: Runs in macOS App Sandbox

## Known Security Considerations

### Current Limitations

1. **Clipboard Access**: ZenLink requires read/write access to the system clipboard
   - This is necessary for functionality
   - No clipboard data is stored or transmitted

2. **URL Processing**: URLs are processed as plain strings
   - No execution of JavaScript or other code
   - Only URL parsing and parameter removal

3. **No Code Signing**: Current releases are not signed with Apple Developer ID
   - Users must manually approve on first launch
   - This will be addressed in future releases

### Recommendations for Sensitive Environments

If you work with sensitive data:

1. **Use Domain Exclusions**: Add internal/sensitive domains to exclusions
2. **Disable When Not Needed**: Toggle ZenLink off when handling sensitive URLs
3. **Review Source Code**: ZenLink is open source - audit the code yourself
4. **Monitor Behavior**: Check the activity log regularly

## Security Updates

Security updates will be released as soon as possible after a vulnerability is confirmed. Users will be notified through:

- GitHub Security Advisories
- GitHub Releases page
- README.md notice (for critical issues)

## Acknowledgments

We appreciate the security research community and will acknowledge security researchers who responsibly disclose vulnerabilities:

- Researchers will be credited in release notes (unless they prefer anonymity)
- A SECURITY.md Hall of Fame may be created for significant contributions

## Questions?

If you have questions about this security policy, please:
- Open a [Discussion](../../discussions)
- Email: security@zenlink.app

## Additional Resources

- [Apple Platform Security](https://support.apple.com/guide/security/welcome/web)
- [macOS App Sandbox](https://developer.apple.com/documentation/security/app_sandbox)
- [OWASP Secure Coding Practices](https://owasp.org/www-project-secure-coding-practices-quick-reference-guide/)

---

**Last Updated**: February 2026
