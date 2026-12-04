# ZAP Scanning Report

ZAP by [Checkmarx](https://checkmarx.com/).


## Summary of Alerts

| Risk Level | Number of Alerts |
| --- | --- |
| High | 0 |
| Medium | 0 |
| Low | 1 |
| Informational | 2 |




## Insights

| Level | Reason | Site | Description | Statistic |
| --- | --- | --- | --- | --- |
| Medium | Exceeded High | http://api:8080 | Percentage of responses with status code 4xx | 98 % |
| Info | Informational | http://api:8080 | Percentage of responses with status code 2xx | 1 % |
| Info | Informational | http://api:8080 | Percentage of endpoints with content type application/json | 15 % |
| Info | Informational | http://api:8080 | Percentage of endpoints with content type application/problem+json | 84 % |
| Info | Informational | http://api:8080 | Percentage of endpoints with method DELETE | 7 % |
| Info | Informational | http://api:8080 | Percentage of endpoints with method GET | 55 % |
| Info | Informational | http://api:8080 | Percentage of endpoints with method POST | 28 % |
| Info | Informational | http://api:8080 | Percentage of endpoints with method PUT | 7 % |
| Info | Informational | http://api:8080 | Count of total endpoints | 52    |







## Alerts

| Name | Risk Level | Number of Instances |
| --- | --- | --- |
| X-Content-Type-Options Header Missing | Low | Systemic |
| A Client Error response code was returned by the server | Informational | 62 |
| Session Management Response Identified | Informational | 1 |




## Alert Detail



### [ X-Content-Type-Options Header Missing ](https://www.zaproxy.org/docs/alerts/10021/)



##### Low (Medium)

### Description

The Anti-MIME-Sniffing header X-Content-Type-Options was not set to 'nosniff'. This allows older versions of Internet Explorer and Chrome to perform MIME-sniffing on the response body, potentially causing the response body to be interpreted and displayed as a content type other than the declared content type. Current (early 2014) and legacy versions of Firefox will use the declared content type (if one is set), rather than performing MIME-sniffing.

* URL: http://api:8080/api/v1/assets%3Fcategory=Laptop&departmentProgram=Computer%2520Science&availability=available&type=physical&search=laptop&page=1&pageSize=20
  * Node Name: `http://api:8080/api/v1/assets (availability,category,departmentProgram,page,pageSize,search,type)`
  * Method: `GET`
  * Parameter: `x-content-type-options`
  * Attack: ``
  * Evidence: ``
  * Other Info: `This issue still applies to error type pages (401, 403, 500, etc.) as those pages are often still affected by injection issues, in which case there is still concern for browsers sniffing pages away from their actual content type.
At "High" threshold this scan rule will not alert on client or server error responses.`
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000003
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000003`
  * Method: `GET`
  * Parameter: `x-content-type-options`
  * Attack: ``
  * Evidence: ``
  * Other Info: `This issue still applies to error type pages (401, 403, 500, etc.) as those pages are often still affected by injection issues, in which case there is still concern for browsers sniffing pages away from their actual content type.
At "High" threshold this scan rule will not alert on client or server error responses.`
* URL: http://api:8080/api/v1/assets/tickets%3Fstatus=pending,approved&assetCategory=Laptop&courseId=10000000-0000-4000-8000-000000000001&researchLabId=20000000-0000-4000-8000-000000000001&projectId=30000000-0000-4000-8000-000000000001&page=1&pageSize=20
  * Node Name: `http://api:8080/api/v1/assets/tickets (assetCategory,courseId,page,pageSize,projectId,researchLabId,status)`
  * Method: `GET`
  * Parameter: `x-content-type-options`
  * Attack: ``
  * Evidence: ``
  * Other Info: `This issue still applies to error type pages (401, 403, 500, etc.) as those pages are often still affected by injection issues, in which case there is still concern for browsers sniffing pages away from their actual content type.
At "High" threshold this scan rule will not alert on client or server error responses.`
* URL: http://api:8080/api/v1/health
  * Node Name: `http://api:8080/api/v1/health`
  * Method: `GET`
  * Parameter: `x-content-type-options`
  * Attack: ``
  * Evidence: ``
  * Other Info: `This issue still applies to error type pages (401, 403, 500, etc.) as those pages are often still affected by injection issues, in which case there is still concern for browsers sniffing pages away from their actual content type.
At "High" threshold this scan rule will not alert on client or server error responses.`
* URL: http://api:8080/api/v1/assets
  * Node Name: `http://api:8080/api/v1/assets ()({name,type,category,departmentProgram,units,defaultLoanDays})`
  * Method: `POST`
  * Parameter: `x-content-type-options`
  * Attack: ``
  * Evidence: ``
  * Other Info: `This issue still applies to error type pages (401, 403, 500, etc.) as those pages are often still affected by injection issues, in which case there is still concern for browsers sniffing pages away from their actual content type.
At "High" threshold this scan rule will not alert on client or server error responses.`

Instances: Systemic


### Solution

Ensure that the application/web server sets the Content-Type header appropriately, and that it sets the X-Content-Type-Options header to 'nosniff' for all web pages.
If possible, ensure that the end user uses a standards-compliant and modern web browser that does not perform MIME-sniffing at all, or that can be directed by the web application/web server to not perform MIME-sniffing.

### Reference


* [ https://learn.microsoft.com/en-us/previous-versions/windows/internet-explorer/ie-developer/compatibility/gg622941(v=vs.85) ](https://learn.microsoft.com/en-us/previous-versions/windows/internet-explorer/ie-developer/compatibility/gg622941(v=vs.85))
* [ https://owasp.org/www-community/Security_Headers ](https://owasp.org/www-community/Security_Headers)


#### CWE Id: [ 693 ](https://cwe.mitre.org/data/definitions/693.html)


#### WASC Id: 15

#### Source ID: 3

### [ A Client Error response code was returned by the server ](https://www.zaproxy.org/docs/alerts/100000/)



##### Informational (High)

### Description

A response code of 400 was returned by the server.
This may indicate that the application is failing to handle unexpected input correctly.
Raised by the 'Alert on HTTP Response Code Error' script

* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000004
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000004`
  * Method: `DELETE`
  * Parameter: ``
  * Attack: ``
  * Evidence: `409`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000004/
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000004/`
  * Method: `DELETE`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8
  * Node Name: `http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8`
  * Method: `DELETE`
  * Parameter: ``
  * Attack: ``
  * Evidence: `409`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8/
  * Node Name: `http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8/`
  * Method: `DELETE`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080
  * Node Name: `http://api:8080`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `404`
  * Other Info: ``
* URL: http://api:8080
  * Node Name: `http://api:8080`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/
  * Node Name: `http://api:8080/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/8773124145458530148
  * Node Name: `http://api:8080/8773124145458530148`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `404`
  * Other Info: ``
* URL: http://api:8080/api
  * Node Name: `http://api:8080/api`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `404`
  * Other Info: ``
* URL: http://api:8080/api
  * Node Name: `http://api:8080/api`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/
  * Node Name: `http://api:8080/api/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/539536358409147791
  * Node Name: `http://api:8080/api/539536358409147791`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `404`
  * Other Info: ``
* URL: http://api:8080/api/v1
  * Node Name: `http://api:8080/api/v1`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `404`
  * Other Info: ``
* URL: http://api:8080/api/v1
  * Node Name: `http://api:8080/api/v1`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/
  * Node Name: `http://api:8080/api/v1/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/2009964337423021753
  * Node Name: `http://api:8080/api/v1/2009964337423021753`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `404`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets
  * Node Name: `http://api:8080/api/v1/assets`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets%3Fcategory=Laptop&departmentProgram=Computer+Science&availability=http%253A%252F%252Fwww.google.com%252F&type=physical&search=laptop&page=1&pageSize=20
  * Node Name: `http://api:8080/api/v1/assets (availability,category,departmentProgram,page,pageSize,search,type)`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `400`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets%3Fcategory=Laptop&departmentProgram=Computer+Science&availability=available&type=www.google.com%253A80%252Fsearch%253Fq%253DZAP&search=laptop&page=1&pageSize=20
  * Node Name: `http://api:8080/api/v1/assets (availability,category,departmentProgram,page,pageSize,search,type)`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/
  * Node Name: `http://api:8080/api/v1/assets/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002/
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002/4941219158234087245
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002/4941219158234087245`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `404`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002/actuator/health
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002/actuator/health`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000003/
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000003/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/6727550841730026972
  * Node Name: `http://api:8080/api/v1/assets/6727550841730026972`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `404`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/allocations%3FcourseId=10000000-0000-4000-8000-000000000001&researchLabId=20000000-0000-4000-8000-000000000002
  * Node Name: `http://api:8080/api/v1/assets/allocations (courseId,researchLabId)`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `400`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/allocations%3FcourseId=697424214967629081.owasp.org&researchLabId=20000000-0000-4000-8000-000000000002
  * Node Name: `http://api:8080/api/v1/assets/allocations (courseId,researchLabId)`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/allocations/
  * Node Name: `http://api:8080/api/v1/assets/allocations/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets
  * Node Name: `http://api:8080/api/v1/assets/tickets`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets%3Fstatus=http%253A%252F%252Fwww.google.com%252F&assetCategory=Laptop&courseId=10000000-0000-4000-8000-000000000001&researchLabId=20000000-0000-4000-8000-000000000001&projectId=30000000-0000-4000-8000-000000000001&page=1&pageSize=20
  * Node Name: `http://api:8080/api/v1/assets/tickets (assetCategory,courseId,page,pageSize,projectId,researchLabId,status)`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `400`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets%3Fstatus=pending%252Capproved&assetCategory=Laptop&courseId=10000000-0000-4000-8000-000000000001&researchLabId=20000000-0000-4000-8000-000000000001&projectId=http%253A%252F%252Fwww.google.com%252F&page=1&pageSize=20
  * Node Name: `http://api:8080/api/v1/assets/tickets (assetCategory,courseId,page,pageSize,projectId,researchLabId,status)`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/
  * Node Name: `http://api:8080/api/v1/assets/tickets/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8/
  * Node Name: `http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8/3173784569736247862
  * Node Name: `http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8/3173784569736247862`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `404`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/5197537858420971942
  * Node Name: `http://api:8080/api/v1/assets/tickets/5197537858420971942`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `404`
  * Other Info: ``
* URL: http://api:8080/api/v1/health/
  * Node Name: `http://api:8080/api/v1/health/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets
  * Node Name: `http://api:8080/api/v1/assets ()({name,type,category,departmentProgram,units,defaultLoanDays})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `400`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets
  * Node Name: `http://api:8080/api/v1/assets ()({name,type,category,departmentProgram,units,defaultLoanDays})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/
  * Node Name: `http://api:8080/api/v1/assets/ ()({name,type,category,departmentProgram,units,defaultLoanDays})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002/return
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002/return ()({token,checkInCode})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `400`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002/return
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002/return ()({token,checkInCode})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002/return/
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002/return/ ()({token,checkInCode})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets
  * Node Name: `http://api:8080/api/v1/assets/tickets ()({courseId,projectId,notes,items:[{assetId,quantity,loanDays},{assetId,quantity},{assetId,amount}]})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `400`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets
  * Node Name: `http://api:8080/api/v1/assets/tickets ()({courseId,projectId,notes,items:[{assetId,quantity,loanDays},{assetId,quantity},{assetId,amount}]})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `403`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets
  * Node Name: `http://api:8080/api/v1/assets/tickets ()({courseId,projectId,notes,items:[{assetId,quantity,loanDays},{assetId,quantity},{assetId,amount}]})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/
  * Node Name: `http://api:8080/api/v1/assets/tickets/ ()({courseId,projectId,notes,items:[{assetId,quantity,loanDays},{assetId,quantity},{assetId,amount}]})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8/allocate/
  * Node Name: `http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8/allocate/`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/computeMetadata/v1/
  * Node Name: `http://api:8080/computeMetadata/v1/ ()({token,checkInCode})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/latest/meta-data/
  * Node Name: `http://api:8080/latest/meta-data/ ()({token,checkInCode})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/metadata/instance
  * Node Name: `http://api:8080/metadata/instance ()({token,checkInCode})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/metadata/v1
  * Node Name: `http://api:8080/metadata/v1 ()({token,checkInCode})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/opc/v1/instance/
  * Node Name: `http://api:8080/opc/v1/instance/ ()({token,checkInCode})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/opc/v2/instance/
  * Node Name: `http://api:8080/opc/v2/instance/ ()({token,checkInCode})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/openstack/latest/meta_data.json
  * Node Name: `http://api:8080/openstack/latest/meta_data.json ()({token,checkInCode})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000003
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000003 ()({name,type,category,departmentProgram,units,defaultLoanDays})`
  * Method: `PUT`
  * Parameter: ``
  * Attack: ``
  * Evidence: `400`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000003
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000003 ()({name,type,category,departmentProgram,units,defaultLoanDays})`
  * Method: `PUT`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000003/
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000003/ ()({name,type,category,departmentProgram,units,defaultLoanDays})`
  * Method: `PUT`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8
  * Node Name: `http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8 ()({status,reason})`
  * Method: `PUT`
  * Parameter: ``
  * Attack: ``
  * Evidence: `400`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8
  * Node Name: `http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8 ()({status,reason})`
  * Method: `PUT`
  * Parameter: ``
  * Attack: ``
  * Evidence: `409`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8
  * Node Name: `http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8 ()({status,reason})`
  * Method: `PUT`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8/
  * Node Name: `http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8/ ()({status,reason})`
  * Method: `PUT`
  * Parameter: ``
  * Attack: ``
  * Evidence: `429`
  * Other Info: ``


Instances: 62

### Solution



### Reference



#### CWE Id: [ 388 ](https://cwe.mitre.org/data/definitions/388.html)


#### WASC Id: 20

#### Source ID: 4

### [ Session Management Response Identified ](https://www.zaproxy.org/docs/alerts/10112/)



##### Informational (Medium)

### Description

The given response has been identified as containing a session management token. The 'Other Info' field contains a set of header tokens that can be used in the Header Based Session Management Method. If the request is in a context which has a Session Management Method set to "Auto-Detect" then this rule will change the session management to use the tokens identified.

* URL: http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8/allocate
  * Node Name: `http://api:8080/api/v1/assets/tickets/0cd7c8cb-3a1c-4fa3-9752-a0bcd18f3cd8/allocate`
  * Method: `POST`
  * Parameter: `allocations[1].devices[0].token`
  * Attack: ``
  * Evidence: `allocations[1].devices[0].token`
  * Other Info: `json:allocations[1].devices[0].token
json:allocations[1].devices[1].token`


Instances: 1

### Solution

This is an informational alert rather than a vulnerability and so there is nothing to fix.

### Reference


* [ https://www.zaproxy.org/docs/desktop/addons/authentication-helper/session-mgmt-id/ ](https://www.zaproxy.org/docs/desktop/addons/authentication-helper/session-mgmt-id/)



#### Source ID: 3


