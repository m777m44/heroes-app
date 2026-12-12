import { Command } from 'commander';
import { TaskFlowSDK } from '@taskflow/sdk';
const program = new Command();
program.name('taskflow').description('TaskFlow CLI');
program.command('tasks').description('Tasks').command('list').option('--status <s>').action(async (opts: any) => {
  const sdk = new TaskFlowSDK(process.env.API_URL, process.env.API_KEY);
  console.log(await sdk.getTasks({ status: opts.status }));
});
program.parse();