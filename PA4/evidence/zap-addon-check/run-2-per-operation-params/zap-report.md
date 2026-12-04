# ZAP Scanning Report

ZAP by [Checkmarx](https://checkmarx.com/).


## Summary of Alerts

| Risk Level | Number of Alerts |
| --- | --- |
| High | 0 |
| Medium | 0 |
| Low | 1 |
| Informational | 1 |




## Insights

| Level | Reason | Site | Description | Statistic |
| --- | --- | --- | --- | --- |
| Info | Informational | http://api:8080 | Percentage of responses with status code 2xx | 35 % |
| Info | Informational | http://api:8080 | Percentage of responses with status code 4xx | 64 % |
| Info | Informational | http://api:8080 | Percentage of endpoints with content type application/json | 35 % |
| Info | Informational | http://api:8080 | Percentage of endpoints with content type application/problem+json | 64 % |
| Info | Informational | http://api:8080 | Percentage of endpoints with method DELETE | 14 % |
| Info | Informational | http://api:8080 | Percentage of endpoints with method GET | 42 % |
| Info | Informational | http://api:8080 | Percentage of endpoints with method POST | 28 % |
| Info | Informational | http://api:8080 | Percentage of endpoints with method PUT | 14 % |
| Info | Informational | http://api:8080 | Count of total endpoints | 14    |







## Alerts

| Name | Risk Level | Number of Instances |
| --- | --- | --- |
| X-Content-Type-Options Header Missing | Low | 5 |
| A Client Error response code was returned by the server | Informational | 9 |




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
* URL: http://api:8080/api/v1/assets/tickets/3ccf2674-4ed8-443b-a4d1-dc3c680a4dce
  * Node Name: `http://api:8080/api/v1/assets/tickets/3ccf2674-4ed8-443b-a4d1-dc3c680a4dce`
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


Instances: 5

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

A response code of 401 was returned by the server.
This may indicate that the application is failing to handle unexpected input correctly.
Raised by the 'Alert on HTTP Response Code Error' script

* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000004
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000004`
  * Method: `DELETE`
  * Parameter: ``
  * Attack: ``
  * Evidence: `401`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/3ccf2674-4ed8-443b-a4d1-dc3c680a4dce
  * Node Name: `http://api:8080/api/v1/assets/tickets/3ccf2674-4ed8-443b-a4d1-dc3c680a4dce`
  * Method: `DELETE`
  * Parameter: ``
  * Attack: ``
  * Evidence: `401`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/allocations%3FcourseId=10000000-0000-4000-8000-000000000001&researchLabId=20000000-0000-4000-8000-000000000002
  * Node Name: `http://api:8080/api/v1/assets/allocations (courseId,researchLabId)`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `401`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets
  * Node Name: `http://api:8080/api/v1/assets ()({name,type,category,departmentProgram,units,defaultLoanDays})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `401`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002/return
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000002/return ()({token,checkInCode})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `401`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets
  * Node Name: `http://api:8080/api/v1/assets/tickets ()({courseId,projectId,notes,items:[{assetId,quantity,loanDays},{assetId,quantity},{assetId,amount}]})`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `401`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/3ccf2674-4ed8-443b-a4d1-dc3c680a4dce/allocate
  * Node Name: `http://api:8080/api/v1/assets/tickets/3ccf2674-4ed8-443b-a4d1-dc3c680a4dce/allocate`
  * Method: `POST`
  * Parameter: ``
  * Attack: ``
  * Evidence: `401`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000003
  * Node Name: `http://api:8080/api/v1/assets/50000000-0000-4000-8000-000000000003 ()({name,type,category,departmentProgram,units,defaultLoanDays})`
  * Method: `PUT`
  * Parameter: ``
  * Attack: ``
  * Evidence: `401`
  * Other Info: ``
* URL: http://api:8080/api/v1/assets/tickets/3ccf2674-4ed8-443b-a4d1-dc3c680a4dce
  * Node Name: `http://api:8080/api/v1/assets/tickets/3ccf2674-4ed8-443b-a4d1-dc3c680a4dce ()({status,reason})`
  * Method: `PUT`
  * Parameter: ``
  * Attack: ``
  * Evidence: `401`
  * Other Info: ``


Instances: 9

### Solution



### Reference



#### CWE Id: [ 388 ](https://cwe.mitre.org/data/definitions/388.html)


#### WASC Id: 20

#### Source ID: 4


