"use client";
import React, { useState } from 'react';
import { openContractCall } from '@stacks/connect';
import { uintCV, standardPrincipalCV } from '@stacks/transactions';

interface ProposalForm {
  assetId: string;
  title: string;
  description: string;
  startOffset: number;
  duration: number;
  quorum: number;
}

export default function GovernancePage() {
  const [form, setForm] = useState<ProposalForm>({ assetId: '1', title: '', description: '', startOffset: 1, duration: 20, quorum: 10 });
  const [status, setStatus] = useState<string | null>(null);

  const submit = async () => {
    try {
      setStatus('Preparing transaction...');
      await openContractCall({
        contractAddress: process.env.NEXT_PUBLIC_CONTRACT_ADDRESS!,
        contractName: 'governance',
        functionName: 'create-proposal',
        functionArgs: [
          uintCV(Number(form.assetId)),
          // title & description truncated for MVP using ascii; real impl convert to ascii CVs
          // @ts-ignore
          { type: 2, data: form.title },
          // @ts-ignore
          { type: 2, data: form.description },
          uintCV(form.startOffset),
          uintCV(form.startOffset + form.duration),
          uintCV(form.quorum)
        ],
        onFinish: data => setStatus(`Submitted: ${data.txId}`),
        onCancel: () => setStatus('Cancelled')
      });
    } catch (e: any) {
      setStatus(e.message);
    }
  };

  return (
    <div className="space-y-6">
      <h2 className="text-2xl font-semibold">Governance</h2>
      <div className="p-4 bg-white rounded shadow max-w-xl space-y-4">
        <h3 className="font-medium">Create Proposal</h3>
        <input className="border p-2 w-full" placeholder="Title" value={form.title} onChange={e => setForm({ ...form, title: e.target.value })} />
        <textarea className="border p-2 w-full" placeholder="Description" value={form.description} onChange={e => setForm({ ...form, description: e.target.value })} />
        <div className="grid grid-cols-3 gap-2">
          <input className="border p-2" placeholder="Asset ID" value={form.assetId} onChange={e => setForm({ ...form, assetId: e.target.value })} />
          <input className="border p-2" placeholder="Start + blocks" value={form.startOffset} onChange={e => setForm({ ...form, startOffset: Number(e.target.value) })} />
          <input className="border p-2" placeholder="Duration" value={form.duration} onChange={e => setForm({ ...form, duration: Number(e.target.value) })} />
        </div>
        <input className="border p-2 w-full" placeholder="Quorum tokens" value={form.quorum} onChange={e => setForm({ ...form, quorum: Number(e.target.value) })} />
        <button onClick={submit} className="px-4 py-2 bg-blue-600 text-white rounded">Submit Proposal</button>
        {status && <p className="text-sm text-gray-600">{status}</p>}
      </div>
    </div>
  );
}
