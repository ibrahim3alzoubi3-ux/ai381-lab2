
# Lab 5 - Azure Cost Comparison

Student ID: 183703
Application: Churn Prediction API
Region: East US
Currency: USD
Estimate Date: December 14, 2026

## 1. Azure Kubernetes Service (AKS)

Configuration:
- 1 AKS cluster
- Standard tier, No SLA
- 2 Linux B2s nodes
- 730 operating hours per month
- Standard Load Balancer
- Azure Monitor with 0.31 GB of analytics logs per day

| Component | Estimated Monthly Cost |
|---|---:|
| AKS with 2 B2s nodes | $60.74 |
| Standard Load Balancer | $23.25 |
| Azure Monitor | $9.89 |
| **Total** | **$93.88** |

## 2. Azure Container Apps

Configuration:
- Consumption plan
- East US region
- 100,000 HTTP requests per month
- 1 vCPU and 2 GiB memory
- 100 active hours per month
- Scale to zero enabled
- No minimum running replicas

| Component | Estimated Monthly Cost |
|---|---:|
| CPU usage | $4.32 |
| Memory usage | $1.08 |
| HTTP requests | $0.00 |
| **Total** | **$5.40** |

The Container Apps estimate is calculated manually
using the resource prices and free allowances shown
in Azure Pricing Calculator.

## 3. Cost Comparison

| Service | Estimated Monthly Cost |
|---|---:|
| AKS | $93.88 |
| Azure Container Apps | $5.40 |
| Difference | $88.48 |

## 4. Trade-offs

AKS provides greater control over Kubernetes workloads,
networking, and deployment configurations. However,
the nodes continue running even when traffic is low.

Azure Container Apps is easier to manage and supports
scale-to-zero. This can significantly reduce compute
costs when the application has irregular traffic.

For this small Churn Prediction API with low traffic,
Azure Container Apps is more cost-effective under the
assumed workload.

AKS may be preferable for applications requiring
advanced Kubernetes features and greater control.

## 5. Assumptions and Limitations

These are estimates, not actual Azure charges.

The AKS estimate uses continuously running nodes.
The Container Apps estimate assumes only 100 active
hours per month and an unused free allowance.

The comparison does not include all possible costs,
such as storage, network egress, additional monitoring
for Container Apps, or other Azure resources.

Actual costs depend on traffic, resource utilization,
pricing region, and billing conditions.

## 6. Pricing Source

Microsoft Azure Pricing Calculator:
https://azure.microsoft.com/en-us/pricing/calculator/

## Lab 6 — LLM Serving Cost Comparison

| Metric | Laptop GPU (Qwen3 4B) | Cloud-size CPU (Qwen2.5 3B) |
|---|---:|---:|
| Hardware | NVIDIA RTX 3050 4 GB | 2 vCPU, 4 GiB RAM |
| TTFT median, concurrency 1 | 0.08 s | 0.28 s |
| Throughput, concurrency 1 | 14.3 tokens/s | 4.3 tokens/s |
| TTFT median, concurrency 4 | 10.76 s | 32.30 s |
| Throughput, concurrency 4 | 15.0 tokens/s | 6.2 tokens/s |
| Cost per 1M tokens, concurrency 1 | N/A | $13.90 |
| Cost per 1M tokens, concurrency 4 | N/A | $9.73 |

Cloud-size benchmark used a hypothetical Azure Container Apps
running price of $0.216/hour. No Azure resources were billed.

The GPU laptop had better response performance in this test.
The CPU configuration produced higher latency, especially under
concurrent requests. These results use different Qwen models.

A hosted LLM API can be cheaper when traffic is low or irregular,
because keeping a dedicated server running may be inefficient.
Scale-to-zero can reduce idle costs but adds cold-start latency.
