# Nexus IQ Setup Guide

## Overview

Nexus IQ Server provides security and license scanning for your applications. The Nexus IQ Maven plugin (`com.sonatype.clm:clm-maven-plugin`) is currently disabled in this project due to availability issues in public repositories.

## Current Status

- **Plugin Status**: Disabled (commented out in `pom.xml`)
- **Reason**: The plugin is not available in public Maven repositories
- **Impact**: Builds work without Nexus IQ scanning
- **Alternative**: Manual security scanning or using other tools

## How to Enable Nexus IQ Scanning

### Prerequisites

1. **Nexus IQ Server**: Must be running and accessible
2. **Access to Sonatype Repository**: Requires authentication to Sonatype's private repository
3. **Plugin Availability**: The plugin must be available in your Maven repository

### Steps to Enable

1. **Uncomment the plugin in `pom.xml`**:
   ```xml
   <!-- Remove the comment block around the plugin -->
   <plugin>
       <groupId>com.sonatype.clm</groupId>
       <artifactId>clm-maven-plugin</artifactId>
       <version>1.8.0</version>
       <configuration>
           <serverUrl>${nexus.iq.serverUrl}</serverUrl>
           <username>${nexus.iq.username}</username>
           <password>${nexus.iq.password}</password>
           <applicationId>${nexus.iq.applicationId}</applicationId>
           <stage>${nexus.iq.stage}</stage>
           <failOnPolicyViolation>false</failOnPolicyViolation>
       </configuration>
       <executions>
           <execution>
               <id>nexus-iq-evaluate</id>
               <phase>verify</phase>
               <goals>
                   <goal>evaluate</goal>
               </goals>
           </execution>
       </executions>
   </plugin>
   ```

2. **Add Sonatype Repository** (if not already present):
   ```xml
   <repositories>
       <repository>
           <id>sonatype-private</id>
           <name>Sonatype Private Repository</name>
           <url>https://repository.sonatype.org/content/repositories/releases/</url>
           <releases>
               <enabled>true</enabled>
           </releases>
           <snapshots>
               <enabled>false</enabled>
           </snapshots>
       </repository>
   </repositories>
   ```

3. **Configure Jenkins Pipeline**:
   - Uncomment the Nexus IQ scan step in `Jenkinsfile`
   - Ensure environment variables are set correctly

### Configuration Properties

The following properties are defined in `pom.xml`:

```xml
<nexus.iq.serverUrl>http://localhost:8070</nexus.iq.serverUrl>
<nexus.iq.username>admin</nexus.iq.username>
<nexus.iq.password>admin123</nexus.iq.password>
<nexus.iq.applicationId>nexus-pipeline-demo</nexus.iq.applicationId>
<nexus.iq.stage>build</nexus.iq.stage>
```

### Running with Nexus IQ

Once enabled, you can run the build with Nexus IQ scanning:

```bash
# Build with Nexus IQ scanning
mvn clean install

# Or run the scan separately
mvn com.sonatype.clm:clm-maven-plugin:1.8.0:evaluate
```

## Alternative Security Scanning

If Nexus IQ is not available, consider these alternatives:

1. **OWASP Dependency Check**:
   ```xml
   <plugin>
       <groupId>org.owasp</groupId>
       <artifactId>dependency-check-maven</artifactId>
       <version>8.4.0</version>
       <executions>
           <execution>
               <goals>
                   <goal>check</goal>
               </goals>
           </execution>
       </executions>
   </plugin>
   ```

2. **Snyk Security**:
   ```bash
   # Install Snyk CLI
   npm install -g snyk
   
   # Test dependencies
   snyk test
   ```

3. **GitHub Dependabot**: Enable in your repository for automatic security updates

## Troubleshooting

### Common Issues

1. **Plugin Not Found**: Ensure you have access to Sonatype's repository
2. **Authentication Failed**: Check Nexus IQ credentials
3. **Server Unreachable**: Verify Nexus IQ Server is running and accessible
4. **Policy Violations**: Review and adjust security policies in Nexus IQ

### Getting Help

- [Nexus IQ Documentation](https://help.sonatype.com/iqserver)
- [Sonatype Support](https://support.sonatype.com/)
- [Maven Plugin Documentation](https://help.sonatype.com/iqserver/analyzing-applications/using-nexus-iq-with-maven)

## Current Workaround

The project currently builds and runs successfully without Nexus IQ scanning. The security scanning step in the Jenkins pipeline is disabled but documented for future use when the plugin becomes available or when you have access to the required repositories.
